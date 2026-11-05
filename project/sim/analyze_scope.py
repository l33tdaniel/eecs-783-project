#!/usr/bin/env python3
"""Summarize repeated, trigger-aligned physical scope traces, not model data.

Each manifest row is: vector,condition,path. Each referenced CSV has columns
seconds,volts, with time zero at the rising edge of the hardware marker.
"""
import argparse
import csv
import json
from pathlib import Path

import numpy as np


def load_traces(manifest, baseline_end):
    if not np.isfinite(baseline_end):
        raise ValueError('baseline end must be finite')
    groups = {}
    with manifest.open(newline='') as f:
        for row in csv.DictReader(f):
            key = (row['vector'], row['condition'])
            path = manifest.parent / row['path']
            data = np.genfromtxt(path, delimiter=',', names=True)
            t = np.atleast_1d(data['seconds'])
            v = np.atleast_1d(data['volts'])
            if len(t) < 2 or not np.isfinite(t).all() or not np.isfinite(v).all() or np.any(np.diff(t) <= 0):
                raise ValueError(f'{path}: need finite, strictly increasing time and voltage samples')
            baseline = t < baseline_end
            if not baseline.any():
                raise ValueError(f'{path}: no samples before baseline end')
            v = v - np.mean(v[baseline])
            if key in groups and (len(t) != len(groups[key][0]) or not np.allclose(t, groups[key][0], rtol=1e-7, atol=1e-12)):
                raise ValueError(f'{path}: time grid differs within {key}')
            groups.setdefault(key, (t, []))[1].append(v)
    if not groups:
        raise ValueError('manifest contains no traces')
    return groups


def analyze(manifest, period, baseline_end):
    if not np.isfinite(period) or period <= 0:
        raise ValueError('period must be finite and positive')
    groups = load_traces(manifest, baseline_end)
    result = []
    for (vector, condition), (t, traces) in sorted(groups.items()):
        samples = np.stack(traces)
        mean = np.mean(samples, axis=0)
        windows = []
        # Marker rises one DES period before the load edge. Round 1 is
        # one further period later. Estimates below are constrained peaks,
        # not independent detections of DES round boundaries.
        for r in range(1, 17):
            expected = (r + 1) * period
            mask = (t >= expected - period / 2) & (t < expected + period / 2)
            if not mask.any():
                raise ValueError(f'{vector}/{condition}: missing samples for round {r}')
            tt = t[mask]
            idx = int(np.argmax(np.abs(mean[mask])))
            windows.append({'round': r, 'expected_seconds': expected,
                            'peak_seconds': float(tt[idx]),
                            'mean_trace_peak_volts': float(mean[mask][idx]),
                            'across_trace_sd_at_peak_volts': float(np.std(samples[:, mask][:, idx], ddof=1)) if len(samples) > 1 else None})
        # First N captures in manifest order. RMS is descriptive voltage,
        # not a round-recovery or attack-success metric.
        span = (t >= 1.5 * period) & (t < 17.5 * period)
        averaging = []
        counts = [n for n in (1, 2, 4, 8, 16, 32, 64) if n <= len(samples)]
        if len(samples) not in counts:
            counts.append(len(samples))
        for n in counts:
            averaged = np.mean(samples[:n, span], axis=0)
            averaging.append({'n': n, 'round_span_rms_volts': float(np.sqrt(np.mean(averaged ** 2)))})
        result.append({'vector': vector, 'condition': condition, 'n': len(samples),
                       'round_windows': windows, 'averaging': averaging})
    return result


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('manifest', type=Path)
    parser.add_argument('--period', type=float, required=True, help='measured DES clock period in seconds')
    parser.add_argument('--baseline-end', type=float, default=0.0, help='baseline uses samples before this time in seconds')
    parser.add_argument('--output', type=Path, required=True)
    args = parser.parse_args()
    if args.period <= 0:
        parser.error('--period must be positive')
    result = analyze(args.manifest, args.period, args.baseline_end)
    args.output.write_text(json.dumps({'period_seconds': args.period, 'baseline_end_seconds': args.baseline_end,
                                     'warning': 'Window-constrained peaks and averaged RMS do not establish DES round detection.',
                                     'groups': result}, indent=2) + '\n')


if __name__ == '__main__':
    main()
