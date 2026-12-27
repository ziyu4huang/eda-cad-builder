#!/usr/bin/env bash
# tests/i2c/run_sim.sh — simulation gates for the I2C master, one variant per run
#
#   tests/i2c/run_sim.sh <sv|xls> <work_dir>
#
# Gates (each writes its log to <work_dir>/ then greps the file — never a pipe):
#   lint      verilator --lint-only -Wall on the core + TB wrapper          -> rc 0
#             (xls: -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL on the generated kernel only)
#   iverilog  self-checking TB (tb/tb_i2c_master.v)                          -> ^PASS checks=N errors=0
#   verilator verilator --binary --timing of the same TB                     -> ^PASS checks=N errors=0
#   cocotb    tb/cocotb/test_i2c_master.py (T1-T12, pin timing + slave model) -> TESTS=12 PASS=12 FAIL=0
# Variants:
#   sv  rtl/i2c_master.v + rtl/i2c_next.v            (hand-written)
#   xls xls/shell/i2c_master.v + <work_dir>/i2c_next.v generated from the DSLX
#       spec by xls/gen.sh (same module ports; generated Verilog is never committed)
# Exit 0 only when all four gates pass. Prints one "GATE <name>: PASS|FAIL" line each.
set -uo pipefail
cd "$(dirname "$0")/../.."
source builder/common.sh
set +e          # gates record their own failures; errexit would stop at the first one
export PATH="$STAGE_ROOT/bin:$PATH"
case "$(uname)" in Darwin) export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}" ;; *) export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}" ;; esac

variant=${1:?variant sv|xls}
work=${2:?work dir}
case "$variant" in
    sv)  RTL="tests/i2c/rtl/i2c_master.v tests/i2c/rtl/i2c_next.v"
         # hand-written code: zero warnings
         LINTOPTS="-Wall" ;;
    xls) tests/i2c/xls/gen.sh "$work" i2c_next || die "xls generation failed"; RTL="tests/i2c/xls/shell/i2c_master.v $work/i2c_next.v"
         # generated kernel: DECLFILENAME (file vs module name) and UNUSEDSIGNAL (XLS one-hot
         # decoder bits) are codegen artefacts; everything else must still be warning-free
         LINTOPTS="-Wall -Wno-DECLFILENAME -Wno-UNUSEDSIGNAL" ;;
    *)   die "unknown variant: $variant" ;;
esac
TB=tests/i2c/tb
mkdir -p "$work"
work="$(cd "$work" && pwd)"

status=0
gate () {   # name, rc, file,ERE
    local name=$1 rc=$2 file=$3 pat=$4
    if [ "$rc" -eq 0 ] && grep -Eq "$pat" "$file"; then
        echo "GATE $name: PASS"
    else
        echo "GATE $name: FAIL (see $file)"
        status=1
    fi
}

# ---- lint -------------------------------------------------------------------
verilator --lint-only $LINTOPTS --top-module i2c_master $RTL > "$work/lint.log" 2>&1
rc=$?
verilator --lint-only $LINTOPTS --top-module tb_i2c_master $RTL $TB/i2c_slave_bfm.v $TB/tb_i2c_master.v >> "$work/lint.log" 2>&1 || rc=$?
if [ "$rc" -eq 0 ] && ! grep -q '^%' "$work/lint.log"; then echo "GATE lint: PASS"; else echo "GATE lint: FAIL (see $work/lint.log)"; status=1; fi   # clean = rc 0 and no %Warning/%Error line

# ---- iverilog TB ------------------------------------------------------------
iverilog -g2012 -o "$work/tb_iv.vvp" $RTL $TB/i2c_slave_bfm.v $TB/tb_i2c_master.v > "$work/iverilog.log" 2>&1 \
    && ( cd "$work" && vvp tb_iv.vvp >> iverilog.log 2>&1 )
rc=$?
gate iverilog "$rc" "$work/iverilog.log" '^PASS checks=[0-9]+ errors=0$'

# ---- Verilator TB -----------------------------------------------------------
rm -rf "$work/obj_dir"
verilator --binary --timing -j 4 -Mdir "$work/obj_dir" -o simv --top-module tb_i2c_master \
    $RTL $TB/i2c_slave_bfm.v $TB/tb_i2c_master.v > "$work/verilator.log" 2>&1 \
    && "$work/obj_dir/simv" >> "$work/verilator.log" 2>&1
rc=$?
gate verilator "$rc" "$work/verilator.log" '^PASS checks=[0-9]+ errors=0$'

# ---- cocotb (iverilog VPI; env trio PYTHONHOME / LIBPYTHON_LOC / COCOTB_RESOLVE_X) ----
SITE_REL="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
case "$SITE_REL" in "$STAGE_ROOT"*) SITE="$SITE_REL" ;; /*) SITE="$STAGE_ROOT$SITE_REL" ;; *) SITE="$STAGE_ROOT/$SITE_REL" ;; esac
if [ "$(uname)" = "Darwin" ]; then LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.dylib"; else LIBPYTHON="$STAGE_ROOT/lib/libpython3.12.so.1.0"; fi
iverilog -g2012 -o "$work/cocotb.vvp" $RTL $TB/cocotb/tb_i2c_cocotb.v > "$work/cocotb.log" 2>&1 \
    && ( cd "$work" && MODULE=test_i2c_master TOPLEVEL=tb_i2c_cocotb TOPLEVEL_LANG=verilog \
         COCOTB_RESOLVE_X=ZEROS PYTHONPATH="$SITE:$REPO_ROOT/$TB/cocotb" PYTHONHOME="$STAGE_ROOT" LIBPYTHON_LOC="$LIBPYTHON" \
         vvp -M "$SITE/cocotb/libs" -m libcocotbvpi_icarus cocotb.vvp >> cocotb.log 2>&1 )
rc=$?
gate cocotb "$rc" "$work/cocotb.log" 'TESTS=12 PASS=12 FAIL=0'

exit $status
