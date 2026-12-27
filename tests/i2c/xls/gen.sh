#!/usr/bin/env bash
# tests/i2c/xls/gen.sh — DSLX spec → combinational Verilog kernel (build product, never committed)
#
#   tests/i2c/xls/gen.sh <work_dir> [module_name]      (default module_name: i2c_next)
#   SPEC=<path> tests/i2c/xls/gen.sh ...               alternative spec (negative controls)
#
# Produces <work_dir>/<module_name>.v with the stage XLS tools, exactly like
# tools/xls2gds.sh (ir_converter → opt → codegen combinational). The module has
# one packed output out[175:0] = {next_state[138:0], prdata[31:0], pready, pslverr,
# scl_oe, sda_oe, irq}; the shell (xls/shell/i2c_master.v) unpacks it.
set -uo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
work=${1:?work dir}; name=${2:-i2c_next}
mkdir -p "$work"
S="$STAGE_ROOT/share/xls/dslx/stdlib"
spec=${SPEC:-tests/i2c/xls/spec/i2c_next.x}
ir_converter_main --dslx_stdlib_path="$S" --top=i2c_next "$spec" > "$work/$name.ir" 2> "$work/$name.err" \
    && opt_main "$work/$name.ir" > "$work/$name.opt.ir" 2>> "$work/$name.err" \
    && codegen_main --generator=combinational --module_name="$name" --output_verilog_path="$work/$name.v" "$work/$name.opt.ir" 2>> "$work/$name.err"
rc=$?
[ $rc -eq 0 ] && [ -s "$work/$name.v" ] || { echo "xls gen FAILED (rc=$rc), see $work/$name.err" >&2; head -5 "$work/$name.err" >&2; exit 1; }
echo "xls: $spec -> $work/$name.v ($(wc -l < "$work/$name.v" | tr -d ' ') lines)"
