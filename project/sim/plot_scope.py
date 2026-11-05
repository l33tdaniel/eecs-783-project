#!/usr/bin/env python3
"""Plot matched, trigger-aligned scope captures from the analysis manifest.

Use active-DES conditions with the board marker. Marker-free controls require
separate acquisition/analysis and must not be given artificial round markers.
"""
import argparse
import re
from pathlib import Path

import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
import numpy as np

from analyze_scope import load_traces


def plot(manifest, period, baseline_end, outdir, conditions):
    if not np.isfinite(period) or period <= 0:
        raise ValueError('period must be finite and positive')
    if len(conditions) != 2 or conditions[0] == conditions[1]:
        raise ValueError('select two different active-DES conditions')
    groups = load_traces(manifest, baseline_end)
    vectors = sorted({v for v, c in groups if c in conditions})
    if not vectors:
        raise ValueError('no matching conditions')
    # Validate every pair before producing any output; never interpolate silently.
    for vector in vectors:
        if any((vector, c) not in groups for c in conditions):
            raise ValueError(f'{vector}: both conditions are required')
        a, b = (groups[(vector, c)][0] for c in conditions)
        if len(a) != len(b) or not np.allclose(a, b, rtol=1e-7, atol=1e-12):
            raise ValueError(f'{vector}: time grid differs between conditions')
        if a[0] > 1.5 * period or a[-1] < 17.5 * period:
            raise ValueError(f'{vector}: trace does not cover all round windows')
    outdir.mkdir(parents=True, exist_ok=True)
    outputs = []
    for number, vector in enumerate(vectors, 1):
        fig, axes = plt.subplots(2, 1, sharex=True, sharey=True, figsize=(12, 7), constrained_layout=True)
        for ax, condition in zip(axes, conditions):
            t, traces = groups[(vector, condition)]
            samples = np.stack(traces)
            mean = samples.mean(axis=0)
            if len(samples) > 1:
                sd = samples.std(axis=0, ddof=1)
                ax.fill_between(t * 1e6, mean - sd, mean + sd, color='#4678a5', alpha=.25,
                                label='mean ± 1 sample SD')
            ax.plot(t * 1e6, mean, color='#153b63', lw=1, label=f'mean of {len(samples)} traces')
            for r in range(1, 17):
                x = (r + 1) * period * 1e6
                ax.axvline(x, color='#a73731', lw=.55, alpha=.7)
                ax.text(x, .98, str(r), transform=ax.get_xaxis_transform(),
                        ha='center', va='top', fontsize=7, color='#7a2723')
            ax.set_title(f'{condition}: n={len(samples)}')
            ax.set_ylabel('Baseline-corrected voltage (V)')
            ax.grid(alpha=.2)
            ax.legend(loc='lower right', fontsize=8)
        axes[-1].set_xlabel('Time from marker rising edge (µs)')
        fig.suptitle(f'Vector {vector}: expected round times (red), not detected boundaries')
        # Each plot has a unique index even if two labels normalize identically.
        safe = re.sub(r'[^A-Za-z0-9_-]+', '_', vector).strip('_')[:40] or 'vector'
        path = outdir / f'{number:02d}_{safe}_comparison.png'
        fig.savefig(path, dpi=180)
        plt.close(fig)
        outputs.append(path)
    return outputs


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('manifest', type=Path)
    parser.add_argument('--period', required=True, type=float, help='measured clock period in seconds')
    parser.add_argument('--baseline-end', type=float, default=0.0)
    parser.add_argument('--conditions', nargs=2, required=True, metavar=('OFF', 'ON'))
    parser.add_argument('--outdir', required=True, type=Path)
    args = parser.parse_args()
    for path in plot(args.manifest, args.period, args.baseline_end, args.outdir, args.conditions):
        print(path)


if __name__ == '__main__':
    main()
