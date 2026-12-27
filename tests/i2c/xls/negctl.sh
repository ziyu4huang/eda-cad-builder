#!/usr/bin/env bash
# tests/i2c/xls/negctl.sh — negative controls for the xls variant (faults injected in the DSLX spec)
#
#   tests/i2c/xls/negctl.sh <work_dir>
#
# The same four faults as tests/i2c/tb/negctl.sh, applied to a temp copy of
# xls/spec/i2c_next.x, regenerated with xls/gen.sh, must turn the iverilog TB and
# the cocotb T2 test red.
# Exit 0 only when every mutation is red in BOTH.
set -uo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
case "$(uname)" in Darwin) export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}" ;; *) export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}" ;; esac
work=${1:?work dir}; mkdir -p "$work"; work="$(cd "$work" && pwd)"; status=0
TB=tests/i2c/tb; SPEC=tests/i2c/xls/spec/i2c_next.x; MASTER=tests/i2c/xls/shell/i2c_master.v
site_rel="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
case "$site_rel" in "$STAGE_ROOT"*) site="$site_rel" ;; /*) site="$STAGE_ROOT$site_rel" ;; *) site="$STAGE_ROOT/$site_rel" ;; esac
if [ "$(uname)" = "Darwin" ]; then libpython="$STAGE_ROOT/lib/libpython3.12.dylib"; else libpython="$STAGE_ROOT/lib/libpython3.12.so.1.0"; fi

mutate () {   # name perl-expression
    local name=$1 expr=$2 d="$work/mut-$1"
    rm -rf "$d"; mkdir -p "$d/spec"; cp "$SPEC" "$d/spec/i2c_next.x"
    perl -0pi -e "$expr" "$d/spec/i2c_next.x"
    if cmp -s "$d/spec/i2c_next.x" "$SPEC"; then echo "XNEGCTL $name: NOT-APPLIED (expression matched nothing)"; status=1; return 1; fi
    SPEC="$d/spec/i2c_next.x" tests/i2c/xls/gen.sh "$d" i2c_next > "$d/gen.log" 2>&1 || { echo "XNEGCTL $name: GEN-FAILED"; status=1; return 1; }
    iverilog -g2012 -o "$d/tb.vvp" "$MASTER" "$d/i2c_next.v" $TB/i2c_slave_bfm.v $TB/tb_i2c_master.v > "$d/c.log" 2>&1 \
        && ( cd "$d" && vvp tb.vvp > tb.log 2>&1 )
    local iv=RED; grep -Eq '^PASS checks=[0-9]+ errors=0$' "$d/tb.log" 2>/dev/null && iv=GREEN
    iverilog -g2012 -o "$d/cocotb.vvp" "$MASTER" "$d/i2c_next.v" $TB/cocotb/tb_i2c_cocotb.v >> "$d/c.log" 2>&1 \
        && ( cd "$d" && TESTCASE=test_t2_single_write_and_irq MODULE=test_i2c_master TOPLEVEL=tb_i2c_cocotb TOPLEVEL_LANG=verilog \
             COCOTB_RESOLVE_X=ZEROS PYTHONPATH="$site:$REPO_ROOT/$TB/cocotb" PYTHONHOME="$STAGE_ROOT" LIBPYTHON_LOC="$libpython" \
             vvp -M "$site/cocotb/libs" -m libcocotbvpi_icarus cocotb.vvp > cocotb.log 2>&1 )
    local ic=RED; grep -Eq 'TESTS=1 PASS=1 FAIL=0' "$d/cocotb.log" 2>/dev/null && ic=GREEN
    printf 'XNEGCTL %-11s iverilog=%s cocotb=%s | %s\n' "$name" "$iv" "$ic" "$(cat "$d/tb.log" "$d/cocotb.log" 2>/dev/null | grep -m1 -E '^FAIL|ERROR' | cut -c1-90)"
    [ "$iv" = RED ] && [ "$ic" = RED ] || status=1
}
mutate nack-pol   's/Eng \{ set_nack: sda_sync_v, \.\.d \}/Eng { set_nack: !sda_sync_v, ..d }/'
mutate no-stop    's/Eng \{ sda_oe_n: true, fsm_n: S_STOP_B, scl_oe_n: false,/Eng { sda_oe_n: true, fsm_n: S_STOP_B, scl_oe_n: true,/'
mutate short-tlow 's/let eff_dl = if dl < uN\[16\]:2 \{ uN\[16\]:2 \} else \{ dl \};/let eff_dl = (if dl < uN[16]:2 { uN[16]:2 } else { dl }) >> u32:1;/'
mutate sda-glitch 's/uN\[4\]:6 => Eng \{ tick_n: uN\[16\]:0, \.\./uN[4]:6 => Eng { tick_n: uN[16]:0, sda_oe_n: if scl_sync_v { !sda_oe_q(s) } else { sda_oe_q(s) }, ../'
exit $status
