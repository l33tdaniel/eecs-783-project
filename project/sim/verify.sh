#!/usr/bin/env bash
# Run with an activated environment containing requirements.txt dependencies.
set -euo pipefail
cd "$(dirname "$0")/.."
project_python="${PYTHON:-python3}"
project_sim=$(mktemp "${TMPDIR:-/tmp}/des-reference.XXXXXX")
trap 'rm -f "$project_sim"' EXIT
iverilog -g2012 -Wall -o "$project_sim" -I rtl -I tb \
    rtl/des_core.v rtl/fsm_ctrl.v rtl/noise_gen.v rtl/des_top.v tb/des_top_tb.v
vvp -n "$project_sim" | tee sim/verification.log
"$project_python" -m unittest discover -s sim -p 'test_*.py' -v 2>&1 | tee sim/regression.log
"$project_python" sim/vcd2fig.py tb/des_top_tb.vcd --figs figs
"$project_python" sim/trace_model.py --figs figs --out sim/traces.npz
"$project_python" sim/synth_stats.py
