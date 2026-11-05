"""Checks for scope CSV parsing, baseline correction, and window accounting."""
import csv
import tempfile
import unittest
from pathlib import Path

import numpy as np
from analyze_scope import analyze


class ScopeAnalysisChecks(unittest.TestCase):
    def make_trace(self, root, name, times, voltages):
        with (root / name).open('w', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(('seconds', 'volts'))
            writer.writerows(zip(times, voltages))

    def manifest(self, root, names):
        path = root / 'manifest.csv'
        with path.open('w', newline='') as f:
            writer = csv.writer(f)
            writer.writerow(('vector', 'condition', 'path'))
            writer.writerows(('7', 'off', name) for name in names)
        return path

    def test_baseline_peak_and_variation(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            t = np.arange(-2, 181) / 10
            v1 = np.full(len(t), 3.0)
            v2 = np.full(len(t), 5.0)
            # After subtracting each baseline, the mean peak is 2 V and
            # the sample standard deviation at that same point is sqrt(2) V.
            v1[np.isclose(t, 2.0)] += 1
            v2[np.isclose(t, 2.0)] += 3
            self.make_trace(root, 'a.csv', t, v1)
            self.make_trace(root, 'b.csv', t, v2)
            group = analyze(self.manifest(root, ['a.csv', 'b.csv']), 1.0, 0.0)[0]
            first = group['round_windows'][0]
            self.assertEqual(group['n'], 2)
            self.assertEqual(len(group['round_windows']), 16)
            self.assertEqual([x['n'] for x in group['averaging']], [1, 2])
            # One nonzero sample of 160 lies in the round span.
            self.assertAlmostEqual(group['averaging'][1]['round_span_rms_volts'], 2 / np.sqrt(160))
            self.assertAlmostEqual(first['expected_seconds'], 2.0)
            self.assertAlmostEqual(first['peak_seconds'], 2.0)
            self.assertAlmostEqual(first['mean_trace_peak_volts'], 2.0)
            self.assertAlmostEqual(first['across_trace_sd_at_peak_volts'], np.sqrt(2))

    def test_rejects_misaligned_time_grids(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            t = np.arange(-2, 181) / 10
            self.make_trace(root, 'a.csv', t, np.zeros(len(t)))
            self.make_trace(root, 'b.csv', t + 0.01, np.zeros(len(t)))
            with self.assertRaisesRegex(ValueError, 'time grid differs'):
                analyze(self.manifest(root, ['a.csv', 'b.csv']), 1.0, 0.0)

    def test_rejects_missing_baseline(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            t = np.arange(181) / 10
            self.make_trace(root, 'a.csv', t, np.zeros(len(t)))
            with self.assertRaisesRegex(ValueError, 'no samples before baseline'):
                analyze(self.manifest(root, ['a.csv']), 1.0, 0.0)


if __name__ == '__main__':
    unittest.main()
