#!/usr/bin/env bash
# tests/i2c/tb/negctl.sh — negative controls for the I2C simulation gates
#
#   tests/i2c/tb/negctl.sh <sv|xls> <work_dir>
#
# Each mutation of the DUT kernel (applied to a temp copy, the repo tree is not
# touched) must turn the testbenches red. A mutation that leaves a testbench
# green means the testbench is not discriminating and the gate is worthless.
#
#   nack-pol    ACK bit inverted           -> NACK flag wrong (iverilog + cocotb T5/T7)
#   no-stop     SCL never released in STOP_B: no STOP condition ever forms (iverilog + cocotb)
#   short-tlow  half-length SCL low phase  -> tLOW below the Fast-mode minimum (iverilog + cocotb)
#   sda-glitch  SDA moved at mid-high       -> "SDA changes while SCL is high" (iverilog + cocotb)
# Exit 0 only when every mutation is red in BOTH the iverilog TB and cocotb.
set -euo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
export PATH="$STAGE_ROOT/bin:$PATH"
case "$(uname)" in Darwin) export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}" ;; *) export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}" ;; esac

variant=${1:?variant sv|xls}
work=${2:?work dir}
TB=tests/i2c/tb
RTL_MASTER=tests/i2c/rtl/i2c_master.v
case "$variant" in
    sv)  KERNEL=tests/i2c/rtl/i2c_next.v; MASTER=$RTL_MASTER; PAT='set_nack = sda_sync;'; REPL='set_nack = ~sda_sync;' ;;
    xls) die "xls negative controls: tests/i2c/xls/negctl.sh (faults are injected in the DSLX spec)" ;;
    *)   die "unknown variant: $variant" ;;
esac
mkdir -p "$work"; work="$(cd "$work" && pwd)"
status=0

mutate () {   # name perl-expression
    local name=$1 expr=$2 d="$work/mut-$1"
    rm -rf "$d"; mkdir -p "$d"; cp "$MASTER" "$KERNEL" "$d/"
    local k; k="$d/$(basename "$KERNEL")"
    perl -0pi -e "$expr" "$k"
    if cmp -s "$k" "$KERNEL"; then echo "NEGCTL $name: NOT-APPLIED (expression matched nothing)"; status=1; return 1; fi
    # iverilog TB
    iverilog -g2012 -o "$d/tb.vvp" "$d/$(basename "$MASTER")" "$k" $TB/i2c_slave_bfm.v $TB/tb_i2c_master.v > "$d/c.log" 2>&1 \
        && ( cd "$d" && vvp tb.vvp > tb.log 2>&1 ) || true
    local iv=RED
    grep -Eq '^PASS checks=[0-9]+ errors=0$' "$d/tb.log" 2>/dev/null && iv=GREEN
    # cocotb (T2 only, enough to see the colour; env trio per eda-sim-tb)
    local site_rel libpython iv2=RED
    site_rel="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
    case "$site_rel" in "$STAGE_ROOT"*) site="$site_rel" ;; /*) site="$STAGE_ROOT$site_rel" ;; *) site="$STAGE_ROOT/$site_rel" ;; esac
    if [ "$(uname)" = "Darwin" ]; then libpython="$STAGE_ROOT/lib/libpython3.12.dylib"; else libpython="$STAGE_ROOT/lib/libpython3.12.so.1.0"; fi
    iverilog -g2012 -o "$d/cocotb.vvp" "$d/$(basename "$MASTER")" "$k" $TB/cocotb/tb_i2c_cocotb.v > "$d/cocotb.log" 2>&1 \
        && ( cd "$d" && TESTCASE=test_t2_single_write_and_irq MODULE=test_i2c_master TOPLEVEL=tb_i2c_cocotb TOPLEVEL_LANG=verilog \
             COCOTB_RESOLVE_X=ZEROS PYTHONPATH="$site:$REPO_ROOT/$TB/cocotb" PYTHONHOME="$STAGE_ROOT" LIBPYTHON_LOC="$libpython" \
             vvp -M "$site/cocotb/libs" -m libcocotbvpi_icarus cocotb.vvp >> cocotb.log 2>&1 ) || true
    grep -Eq 'TESTS=1 PASS=1 FAIL=0' "$d/cocotb.log" 2>/dev/null && iv2=GREEN
    printf 'NEGCTL %-11s iverilog=%s cocotb=%s | %s\n' "$name" "$iv" "$iv2" "$(cat "$d/tb.log" "$d/cocotb.log" 2>/dev/null | grep -m1 -E '^FAIL|ERROR' | sed 's#^.*/mut-[a-z-]*/##' | cut -c1-90)"
    [ "$iv" = RED ] && [ "$iv2" = RED ] || status=1
}

mutate nack-pol   "s/\$PAT/$REPL/"   2>/dev/null || mutate nack-pol "s/\Q$PAT\E/$REPL/"
# the remaining mutations target the hand-written kernel's own text; for xls the same
# three faults are injected through the DSLX spec in tests/i2c/xls/negctl.sh
if [ "$variant" = sv ]; then
    mutate no-stop    's/(fsm_n   = S_STOP_B;\n                    scl_oe_n= )1\x27b0;/${1}1\x27b1;/'
    mutate short-tlow 's/wire        end_low    = \(tick >= eff_div_low\);/wire        end_low    = (tick >= {1\x27b0, eff_div_low[15:1]});/'
    mutate sda-glitch 's/(            S_BIT_HIGH: begin[^\n]*\n)/$1                if (at_mid) sda_oe_n = ~sda_oe_q;\n/'
fi
exit $status
