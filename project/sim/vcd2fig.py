#!/usr/bin/env python3
"""Render settled clock-edge snapshots from the RTL simulation.

Aliases retain every hierarchical name. Values are sampled after all changes
at each timestamp, avoiding dependence on VCD event ordering within an edge.
"""
import argparse
from pathlib import Path


def read_vcd(path):
    scope, signals, frames, values = [], {}, [], {}
    timestamp, changed = 0, set()
    def flush():
        clk = signals.get('des_top_tb.clk')
        if clk in changed and values.get(clk) == 1:
            frames.append((timestamp, values.copy()))
    for line in Path(path).read_text().splitlines():
        if line.startswith('$scope'):
            scope.append(line.split()[2])
        elif line.startswith('$upscope'):
            scope.pop()
        elif line.startswith('$var'):
            p = line.split()
            signals['.'.join(scope + [p[4]])] = p[3]
        elif line.startswith('#'):
            flush(); changed = set(); timestamp = int(line[1:])
        elif line.startswith(('b', 'B')):
            bits, code = line[1:].split()
            values[code] = None if set(bits.lower()) & set('xz') else int(bits, 2)
            changed.add(code)
        elif line and line[0] in '01xz':
            values[line[1:]] = int(line[0]) if line[0] in '01' else None
            changed.add(line[1:])
    flush()
    return signals, frames


def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('vcd', nargs='?', default='tb/des_top_tb.vcd')
    ap.add_argument('--figs', default='figs')
    args = ap.parse_args()
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    import numpy as np
    names, frames = read_vcd(args.vcd)
    def series(name):
        code = names['des_top_tb.' + name]
        return [snapshot.get(code, 0) or 0 for _, snapshot in frames]
    def activity(*paths):
        out = np.zeros(len(frames))
        for path in paths:
            values = series(path)
            out[1:] += [(a ^ b).bit_count() for a, b in zip(values, values[1:])]
        return out
    cycles = np.arange(len(frames))
    rounds = np.array(series('u_top.u_des.round_no'))
    noise_en = np.array(series('noise_en'))
    des = activity('u_top.u_des.l_r', 'u_top.u_des.r_r')
    noise = activity('u_top.g_noise.u_noise.lfsr', 'u_top.g_noise.u_noise.junk_q',
                     'u_top.g_noise.u_noise.acc_q')
    figs = Path(args.figs); figs.mkdir(parents=True, exist_ok=True)
    first = int(np.flatnonzero(rounds == 1)[0])
    fig, axs = plt.subplots(4, 1, figsize=(11, 7), sharex=True)
    for ax, values, label in zip(axs, [series('u_top.u_fsm.state'), rounds, des, noise_en],
                                 ['FSM state', 'round_no', 'DES toggles', 'noise enable']):
        ax.step(cycles, values, where='post'); ax.set_ylabel(label)
        ax.set_xlim(max(0, first - 3), first + 23); ax.grid(alpha=.3)
    axs[0].set_yticks([0, 1, 2, 3], ['IDLE', 'RUN', 'CHECK', 'GAP'])
    axs[0].set_title('RTL simulation: sequential DES and controller')
    axs[-1].set_xlabel('clock edge index')
    fig.tight_layout(); fig.savefig(figs / 'wave_step1c.png', dpi=150); plt.close(fig)
    turn_on = int(np.flatnonzero(np.diff(noise_en) == 1)[0] + 1)
    fig, axs = plt.subplots(3, 1, figsize=(11, 7), sharex=True)
    for ax, values, label in zip(axs, [des, noise, noise_en],
                                 ['DES toggles', 'LFSR/junk/acc toggles', 'noise enable']):
        ax.step(cycles, values, where='post'); ax.set_ylabel(label)
        ax.axvline(turn_on, color='k', ls=':'); ax.set_xlim(turn_on - 35, turn_on + 60)
        ax.grid(alpha=.3)
    axs[0].set_title('RTL simulation: noise enabled during round 8; continues in DES-idle gap')
    axs[-1].set_xlabel('clock edge index')
    fig.tight_layout(); fig.savefig(figs / 'wave_step2d.png', dpi=150); plt.close(fig)
    print(f'Rendered {len(frames)} settled clock-edge snapshots; noise enabled at edge {turn_on}')


if __name__ == '__main__':
    main()
