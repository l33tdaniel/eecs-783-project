#!/usr/bin/env python3
"""Compare equivalent DES+FSM tops with and without the noise load.

Run from any directory. Writes the complete synthesis logs to synth_report.txt
and a machine-readable generic-cell/FF comparison to synth_summary.json.
These are generic gate counts, not device LUT counts or placed utilization.
"""
import json
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parents[1]
RTL = ['rtl/des_core.v', 'rtl/fsm_ctrl.v', 'rtl/noise_gen.v', 'rtl/des_top.v']


def synth(top, noise=None):
    script = '; '.join('read_verilog -sv -I rtl ' + f for f in RTL)
    if noise is not None:
        script += f'; chparam -set WITH_NOISE {noise} des_top'
    # Flatten both tops before optimization so the baseline is comparable.
    script += (f'; hierarchy -check -top {top}; flatten; proc; opt; fsm; opt; '
               'memory; opt; techmap; opt; stat -json')
    binary = shutil.which('yowasp-yosys') or str(Path(sys.executable).with_name('yowasp-yosys'))
    result = subprocess.run([binary, '-p', script], cwd=ROOT, text=True,
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, check=True)
    out = result.stdout
    marker = out.rfind('"creator":')
    if marker < 0:
        raise RuntimeError('No JSON statistics in synthesis output')
    begin = out.rfind('{', 0, marker)
    stats, _ = json.JSONDecoder().raw_decode(out[begin:])
    module = stats['modules']['\\' + top]
    types = module['num_cells_by_type']
    ff = sum(n for kind, n in types.items() if kind.startswith(('$_DFF', '$_SDFF')))
    return out, dict(cells=module['num_cells'], flip_flops=ff)


def main():
    logs, summary = [], {}
    for name, top, noise in [('des_fsm', 'des_top', 0),
                             ('des_fsm_noise', 'des_top', 1),
                             ('noise_only', 'noise_gen', None)]:
        log, counts = synth(top, noise)
        logs.append(f'CONFIGURATION: {name}\n{log}')
        summary[name] = counts
        print(name, counts)
    summary['overhead'] = {key: summary['des_fsm_noise'][key] - summary['des_fsm'][key]
                           for key in ('cells', 'flip_flops')}
    (ROOT / 'sim/synth_report.txt').write_text('\n'.join(logs))
    (ROOT / 'sim/synth_summary.json').write_text(json.dumps(summary, indent=2) + '\n')
    print('overhead', summary['overhead'])


if __name__ == '__main__':
    main()
