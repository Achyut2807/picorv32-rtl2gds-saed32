#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/.." && pwd -P)
work=$(mktemp -d "${TMPDIR:-/tmp}/picorv32.XXXXXXXX")
echo "Build and logs: $work"
cd "$work"
iverilog -g2012 -s tb_picorv32 -o sim "$root/rtl/picorv32.v" "$root/tb/tb_picorv32.sv"
vvp ./sim "$@" | tee run.log
grep -q '^PASS ' run.log
