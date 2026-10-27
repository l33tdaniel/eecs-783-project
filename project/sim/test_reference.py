"""Regression checks: python -m unittest discover -s sim -p 'test_*.py'."""
from pathlib import Path
import random
import subprocess
import tempfile
import unittest
import numpy as np
from Crypto.Cipher import DES
import trace_model as model
from des_ref import des_encrypt_int
from vcd2fig import read_vcd

ROOT = Path(__file__).resolve().parents[1]


class ReferenceChecks(unittest.TestCase):
    def test_independent_des(self):
        rng = random.Random(783)
        for _ in range(5000):
            key, pt = rng.getrandbits(64), rng.getrandbits(64)
            expected = DES.new(key.to_bytes(8, 'big'), DES.MODE_ECB).encrypt(pt.to_bytes(8, 'big'))
            self.assertEqual(des_encrypt_int(key, pt), int.from_bytes(expected, 'big'))

    def test_maximal_lfsr_period(self):
        # Jump ahead by binary powers of the linear transformation. Verify
        # full order, and exclude every proper divisor using prime factors.
        def apply(columns, state):
            out = 0
            for bit, column in enumerate(columns):
                if state & (1 << bit):
                    out ^= column
            return out
        def jump(state, count):
            columns = [((1 << bit) >> 1) ^ (model.TAPS if bit == 0 else 0)
                       for bit in range(32)]
            while count:
                if count & 1:
                    state = apply(columns, state)
                columns = [apply(columns, column) for column in columns]
                count >>= 1
            return state
        period = (1 << 32) - 1
        self.assertEqual(jump(model.SEED, period), model.SEED)
        for prime in (3, 5, 17, 257, 65537):
            self.assertNotEqual(jump(model.SEED, period // prime), model.SEED)

    def test_noise_recurrence_against_rtl_waveform(self):
        names, frames = read_vcd(ROOT / 'tb/des_top_tb.vcd')
        state = model.NoiseState()
        for _, snapshot in frames:
            def value(path):
                return snapshot[names['des_top_tb.' + path]]
            if not value('rst_n'):
                state = model.NoiseState()
            else:
                state.step(bool(value('noise_en')))
            for field in ('lfsr', 'junk', 'acc'):
                self.assertEqual(value('u_top.g_noise.u_noise.' +
                                       {'lfsr': 'lfsr', 'junk': 'junk_q', 'acc': 'acc_q'}[field]),
                                 getattr(state, field))

    def test_rtl_ciphertexts_and_comparison_coverage(self):
        names, frames = read_vcd(ROOT / 'tb/des_top_tb.vcd')
        checks = [0, 0]
        old_state = None
        for _, snapshot in frames:
            def value(path):
                return snapshot[names['des_top_tb.' + path]]
            for root in ('u_core', 'u_top.u_des'):
                if value(root + '.done'):
                    key, pt = value(root + '.key'), value(root + '.plaintext')
                    expected = DES.new(key.to_bytes(8, 'big'), DES.MODE_ECB).encrypt(pt.to_bytes(8, 'big'))
                    self.assertEqual(value(root + '.ciphertext'), int.from_bytes(expected, 'big'))
            state = value('u_top.u_fsm.state')
            if state == 3 and old_state == 2:
                checks[value('noise_en')] += 1
                self.assertEqual(value('err_count'), 0)
                self.assertEqual(value('pass_led'), 1)
            old_state = state
        self.assertGreaterEqual(checks[0], 30)
        self.assertGreaterEqual(checks[1], 30)

    def test_noise_mode_mismatch_is_fatal(self):
        # Check that a noise-enabled ciphertext mismatch fails the testbench.
        # Corrupt a future expected ciphertext in both configurations only
        # after noise is enabled. This must fail a completed comparison,
        # rather than merely the baseline-equivalence monitor.
        source = (ROOT / 'tb/des_top_tb.v').read_text()
        source = source.replace('noise_en = 1;', "noise_en = 1; u_top.u_fsm.rom_ct[1] = 64'd0; u_baseline.u_fsm.rom_ct[1] = 64'd0;")
        with tempfile.TemporaryDirectory() as directory:
            tb, binary = Path(directory) / 'fault.v', Path(directory) / 'sim'
            tb.write_text(source)
            subprocess.run(['iverilog', '-g2012', '-o', str(binary),
                            '-I', str(ROOT / 'rtl'), '-I', str(ROOT / 'tb'),
                            *[str(ROOT / 'rtl' / name) for name in
                              ('des_core.v', 'fsm_ctrl.v', 'noise_gen.v', 'des_top.v')],
                            str(tb)], check=True, capture_output=True)
            # Keep the negative test's VCD away from the verified evidence.
            (Path(directory) / 'tb').mkdir()
            result = subprocess.run(['vvp', '-n', str(binary)], cwd=directory,
                                    capture_output=True, text=True, timeout=20)
            self.assertNotEqual(result.returncode, 0)
            self.assertNotIn('ALL TESTS PASSED', result.stdout)
            self.assertIn('Controller compare failed, combo 1', result.stdout)

    def test_trigger_alignment_and_silent_null(self):
        amplitudes = np.zeros(model.PERIOD_CYC)
        amplitudes[model.LOAD_CYC:model.LOAD_CYC + 16] = 1
        signal = model.pulse_train(amplitudes)
        analysis = model.analyze([signal])[0]
        self.assertEqual(analysis['detected_count'], 16)
        np.testing.assert_equal(analysis['centers'], analysis['expected_centers'])
        self.assertGreater(analysis['corr'], .99)
        silent = model.analyze([np.zeros_like(signal)])[0]
        self.assertEqual(silent['corr'], 0)
        self.assertEqual(silent['detected_count'], 0)
        self.assertTrue(np.isfinite(silent['corr']))

    def test_continuous_noise_and_model_length(self):
        rng = np.random.default_rng(783)
        state = model.NoiseState()
        before = state.__dict__.copy()
        off = model.synth_trace(0, 0, False, rng, noise_state=state, des_on=False)
        self.assertEqual(state.__dict__, before)
        on = model.synth_trace(0, 0, True, rng, noise_state=state, des_on=False)
        self.assertEqual(len(on), 41 * model.SPP)
        self.assertGreater(np.std(on[18 * model.SPP:]), 5 * np.std(off[18 * model.SPP:]))
        self.assertNotEqual(state.__dict__, before)
        self.assertTrue(np.isfinite(model.analyze([on])[0]['corr']))
        with self.assertRaises(ValueError):
            model.visibility_vs_N([on])


if __name__ == '__main__':
    unittest.main()
