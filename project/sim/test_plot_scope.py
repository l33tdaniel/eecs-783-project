"""Check paired-plot validation using synthetic captures only."""
import csv
import tempfile
import unittest
from pathlib import Path

import numpy as np
from plot_scope import plot


class ScopePlotChecks(unittest.TestCase):
    def fixture(self, root, shift=0):
        t = np.arange(-20, 190) * 1e-7
        for condition in ('off', 'on'):
            with (root / f'{condition}.csv').open('w', newline='') as f:
                w = csv.writer(f)
                w.writerow(('seconds', 'volts'))
                for x in t:
                    w.writerow((x + (shift if condition == 'on' else 0), np.sin(x * 1e6)))
        with (root / 'manifest.csv').open('w', newline='') as f:
            w = csv.writer(f)
            w.writerow(('vector', 'condition', 'path'))
            w.writerow(('0', 'off', 'off.csv'))
            w.writerow(('0', 'on', 'on.csv'))
        return root / 'manifest.csv'

    def test_paired_plot_created(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            outputs = plot(self.fixture(root), 1e-6, 0, root / 'figures', ('off', 'on'))
            self.assertEqual(len(outputs), 1)
            self.assertGreater(outputs[0].stat().st_size, 1000)

    def test_misaligned_conditions_rejected(self):
        with tempfile.TemporaryDirectory() as d:
            root = Path(d)
            manifest = self.fixture(root, shift=1e-8)
            with self.assertRaisesRegex(ValueError, 'time grid differs between conditions'):
                plot(manifest, 1e-6, 0, root / 'figures', ('off', 'on'))
            self.assertFalse((root / 'figures').exists())


if __name__ == '__main__':
    unittest.main()
