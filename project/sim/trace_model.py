#!/usr/bin/env python3
"""Illustrative switching-to-current model, NOT oscilloscope evidence.

The RTL timing is 18 occupied core slots followed by 23 DES-idle slots
(including controller overhead). Noise runs through all 41 slots while
noise_en is high. Its deterministic LFSR/junk/accumulator state continues
between captures; independent Gaussian noise represents the instrument.
A clock-frequency spectral peak can come from the noise load itself: it
is not proof that DES rounds were recovered. Measure real hardware before
claiming a security benefit or an averaging cost.
"""
import argparse
import json
from pathlib import Path
import numpy as np
from des_ref import des_encrypt_int, _permute
from des_tables import IP

FPGA_CLK_MHZ = 1.0  # model clock setting; board clock must be measured
SCOPE_SPS = 20e6
SPP = int(SCOPE_SPS / (FPGA_CLK_MHZ * 1e6))
N_ROUNDS, LOAD_CYC, FP_CYC = 16, 1, 1
BURST_CYC = LOAD_CYC + N_ROUNDS + FP_CYC
IDLE_GAP = 20
PERIOD_CYC = BURST_CYC + IDLE_GAP + 3  # done observation, compare, next launch
GAP_CYC = PERIOD_CYC - BURST_CYC
BUMP_UA, JUNK_UA, SCOPE_N_UA, CORR_N_UA = 2.6, 2.0, 3.0, 5.0
TAPS, SEED = 0x80200003, 0xA57F13DB
MASK64 = (1 << 64) - 1


class NoiseState:
    """Bit-exact RTL recurrence; no reseeding at encryption boundaries."""
    def __init__(self):
        self.lfsr, self.junk, self.acc = SEED, 0, 0

    def step(self, enabled=True):
        if not enabled:
            return 0
        nxt = (self.lfsr >> 1) ^ (TAPS if self.lfsr & 1 else 0)
        swapped = int.from_bytes(nxt.to_bytes(4, 'big'), 'little')
        junk = ((nxt << 32) | (nxt ^ 0xFFFFFFFF)) ^ swapped
        acc = (self.acc + junk) & MASK64
        toggles = ((nxt ^ self.lfsr).bit_count() +
                   (junk ^ self.junk).bit_count() + (acc ^ self.acc).bit_count())
        self.lfsr, self.junk, self.acc = nxt, junk, acc
        return toggles


def round_activity(key, pt):
    tr = []
    des_encrypt_int(key, pt, trace=tr)
    blk = _permute(pt, 64, IP, 64)
    prev = (blk >> 32, blk & 0xFFFFFFFF)
    acts = []
    for l, r in tr:
        acts.append((l ^ prev[0]).bit_count() + (r ^ prev[1]).bit_count())
        prev = l, r
    return np.array(acts, dtype=float)


def pulse_train(amplitudes, spp=SPP):
    t = np.arange(len(amplitudes) * spp)
    signal = np.zeros(len(t))
    for cycle, amplitude in enumerate(amplitudes):
        signal += amplitude * np.exp(-0.5 * ((t - (cycle + .5) * spp) / (.2 * spp)) ** 2)
    return signal


def synth_trace(key, pt, noise_on, rng, amp=2.0, noise_state=None, des_on=True):
    """Origin is the edge accepting start; slot 0 is IP/key load."""
    state = noise_state if noise_state is not None else NoiseState()
    amplitudes = np.zeros(PERIOD_CYC)
    if des_on:
        acts = round_activity(key, pt)
        amplitudes[0] = acts[0] * .2 + 20
        amplitudes[LOAD_CYC:LOAD_CYC + N_ROUNDS] = acts
        amplitudes[BURST_CYC - 1] = 15
    sig = amp * BUMP_UA * pulse_train(amplitudes)
    # The same clock drives DES and the noise load, even while DES is idle.
    noise_toggles = [state.step(noise_on) for _ in range(PERIOD_CYC)]
    sig += JUNK_UA * pulse_train(noise_toggles)
    sig += rng.normal(0, SCOPE_N_UA, len(sig))
    wander = np.convolve(rng.normal(size=len(sig) + 120), np.ones(60) / 60, 'same')[60:-60]
    sig += CORR_N_UA * wander / (wander.std() + 1e-12)
    # This is a DES-idle reference, not a noise-free reference when enabled.
    return sig - sig[BURST_CYC * SPP:].mean()


def analyze(traces, n_rounds=N_ROUNDS, spp=SPP, start=0, tolerance=.25):
    """Trigger-aligned template correlation and local peak estimates.

    Expected slots constrain the search; detections are not independent proof
    of DES leakage. Use noise-only captures as a null experiment.
    """
    offset = start + LOAD_CYC * spp
    template = pulse_train(np.ones(n_rounds), spp)
    template -= template.mean()
    results = []
    for trace in traces:
        seg = np.asarray(trace)[offset:offset + n_rounds * spp]
        if len(seg) != n_rounds * spp:
            raise ValueError('Trace does not contain all triggered round slots')
        centered = seg - seg.mean()
        denom = np.linalg.norm(centered) * np.linalg.norm(template)
        corr = float(centered @ template / denom) if denom else 0.0
        expected = offset + (np.arange(n_rounds) + .5) * spp
        centers = np.full(n_rounds, -1, dtype=int)
        for r in range(n_rounds):
            window = seg[r * spp:(r + 1) * spp]
            peak = int(np.argmax(window))
            if 0 < peak < spp - 1 and np.ptp(window) > 0:
                centers[r] = offset + r * spp + peak
        detected = (centers >= 0) & (np.abs(centers - expected) <= tolerance * spp)
        results.append(dict(round_means=seg.reshape(n_rounds, spp).mean(1),
                            corr=corr, centers=centers, expected_centers=expected,
                            detected_count=int(detected.sum())))
    return results


def _round_spec(segment):
    b = (segment - segment.mean()) * np.hanning(len(segment))
    spectrum = np.abs(np.fft.rfft(b))
    background = np.r_[spectrum[2:8], spectrum[N_ROUNDS + 2:N_ROUNDS + 8]].mean()
    return float(spectrum[N_ROUNDS] / (background + 1e-9))


def round_segment(s):
    return s[LOAD_CYC * SPP:(LOAD_CYC + N_ROUNDS) * SPP]


def visibility(traces):
    return float(np.mean([_round_spec(round_segment(s)) for s in traces]))


def visibility_vs_N(traces):
    if len(traces) < 64:
        raise ValueError('Averaging study requires at least 64 traces')
    return np.array([_round_spec(np.mean([round_segment(s) for s in traces[:n]], axis=0))
                     for n in (1, 2, 4, 8, 16, 32, 64)])


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('--out', default='traces.npz')
    ap.add_argument('--figs', default='figs')
    ap.add_argument('--ntr', type=int, default=64)
    args = ap.parse_args()
    if args.ntr < 64:
        ap.error('--ntr must be at least 64 for the averaging study')
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    figs = Path(args.figs)
    figs.mkdir(parents=True, exist_ok=True)
    # Repeats of a fixed vector keep data-dependent variation out of averaging.
    key, pt = 0x0123456789ABCDEF, 0x4E6F772069732074
    rng = np.random.default_rng(783)
    state, null_state = NoiseState(), NoiseState()
    clean, noise, null = [], [], []
    for _ in range(args.ntr):
        clean.append(synth_trace(key, pt, False, rng))
        noise.append(synth_trace(key, pt, True, rng, noise_state=state))
        null.append(synth_trace(key, pt, True, rng, noise_state=null_state, des_on=False))
    centers = (LOAD_CYC + np.arange(N_ROUNDS) + .5) * SPP
    fig, axs = plt.subplots(4, 1, figsize=(11, 7), sharex=True)
    for ax, trace in zip(axs, clean):
        ax.plot(trace, lw=.8)
        for center in centers:
            ax.axvline(center, color='r', alpha=.3)
    axs[0].set_title('MODEL: noise OFF; red markers = expected round centres')
    axs[-1].set_xlabel('samples from accepted start edge')
    fig.tight_layout(); fig.savefig(figs / 'fig3a_rounds_clean.png', dpi=150); plt.close(fig)
    fig, axs = plt.subplots(3, 1, figsize=(11, 7), sharex=True)
    for ax, trace, title in zip(axs, [clean[0], noise[0], null[0]],
                                ['DES, noise OFF', 'DES, noise ON', 'Noise only (DES halted)']):
        ax.plot(trace, lw=.8); ax.set_title('MODEL: ' + title); ax.grid(alpha=.3)
    axs[-1].set_xlabel('samples from accepted start edge')
    fig.tight_layout(); fig.savefig(figs / 'fig3b_noise_effect.png', dpi=150); plt.close(fig)
    fig, ax = plt.subplots(figsize=(7, 5))
    for traces, label in [(clean, 'DES / noise OFF'), (noise, 'DES / noise ON'), (null, 'Noise only')]:
        ax.plot([1, 2, 4, 8, 16, 32, 64], visibility_vs_N(traces), 'o-', label=label)
    ax.set_xscale('log', base=2); ax.set_xlabel('traces averaged N')
    ax.set_ylabel('clock-bin amplitude / background amplitude')
    ax.set_title('MODEL: clock periodicity can originate in the noise load')
    ax.legend(); ax.grid(alpha=.3)
    fig.tight_layout(); fig.savefig(figs / 'fig3c_averaging.png', dpi=150); plt.close(fig)
    summary = {name: dict(single_trace_clock_bin=visibility(traces),
                          averaged_clock_bin=visibility_vs_N(traces).tolist(),
                          first_trace_correlation=analyze(traces[:1])[0]['corr'])
               for name, traces in [('clean', clean), ('noise', noise), ('noise_only', null)]}
    np.savez(args.out, clean=np.stack(clean), noise=np.stack(noise), noise_only=np.stack(null))
    (figs / 'model_summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    print(json.dumps(summary, indent=2))


if __name__ == '__main__':
    main()
