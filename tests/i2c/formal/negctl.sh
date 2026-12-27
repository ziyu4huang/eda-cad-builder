#!/usr/bin/env bash
# tests/i2c/formal/negctl.sh — negative controls for the formal gate (props.sby)
#
#   tests/i2c/formal/negctl.sh <sv|xls> <work_dir>
#
# Each mutated kernel (temp copy; the repo tree is not touched) must make the
# proof FAIL — a mutation the proof does not catch means the property set is
# not discriminating.
#   sda-glitch    SDA moved at mid-high                 -> P1 (SDA changes while SCL high)
#   div-min       drop the 2-cycle minimum low phase     -> P1 for DIV_LOW = 1 (tSU:DAT would be 0)
#   scl-stuck     SCL not released in BIT_HIGH           -> P4 (SCL released in high phases)
#   div-writable  DIVIDER writable while busy            -> P8 (DIVIDER frozen while BUSY)
# Exit 0 only when every mutation is RED.
set -euo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
export PATH="$STAGE_ROOT/bin:$PATH"
variant=${1:?variant sv|xls}
work=${2:?work dir}
case "$variant" in
    sv)  KERNEL=tests/i2c/rtl/i2c_next.v ;;
    xls) die "xls negative controls: tests/i2c/xls/negctl.sh" ;;
    *)   die "unknown variant: $variant" ;;
esac
mkdir -p "$work"; work="$(cd "$work" && pwd)"; status=0
WRAP="$REPO_ROOT/tests/i2c/formal/props_wrapper.v"
while [ "$variant" = sv ]; do   # mutations target the hand-written kernel's text (xls: see tests/i2c/xls/negctl.sh)
    mut () {   # name perl-expression
        local name=$1 expr=$2 d="$work/fmut-$1"
        rm -rf "$d"; mkdir -p "$d"; cp "$KERNEL" "$d/i2c_next.v"
        perl -0pi -e "$expr" "$d/i2c_next.v"
        if cmp -s "$d/i2c_next.v" "$KERNEL"; then echo "FNEGCTL $name: NOT-APPLIED"; status=1; return; fi
        cat > "$d/props.sby" <<SBY
[options]
mode bmc
depth 24

[engines]
smtbmc yices

[script]
read -formal i2c_next.v
read -formal props_wrapper.v
prep -top props_wrapper

[files]
$d/i2c_next.v
$WRAP
SBY
        ( cd "$REPO_ROOT" && sby -f -d "$d/run" "$d/props.sby" > "$d/sby.log" 2>&1 ) || true
        local res=UNKNOWN                      # RED only on an explicit counterexample
        grep -Eqi 'returned fail( for basecase)?$' "$d/sby.log" && res=RED
        grep -Eqi 'returned pass( for basecase)?$' "$d/sby.log" && res=GREEN
        printf 'FNEGCTL %-12s %s | %s\n' "$name" "$res" "$(grep -m1 -o 'Assert failed in props_wrapper: props_wrapper.v:[0-9.]*' "$d/sby.log")"
        [ "$res" = RED ] || status=1
    }
    mut sda-glitch   's/(            S_BIT_HIGH: begin[^\n]*\n)/$1                if (at_mid) sda_oe_n = ~sda_oe_q;\n/'
    mut div-min      's/wire \[15:0\] eff_div_low = \(div_low < 16.d2\) \? 16.d2 : div_low;/wire [15:0] eff_div_low = div_low;/'
    mut scl-stuck    's/(            S_BIT_HIGH: begin[^\n]*\n)/$1                scl_oe_n = 1\x27b1;\n/'
    mut div-writable 's/wr_div_ok = wr_div & ~busy & \(fsm == S_IDLE\);/wr_div_ok = wr_div;/'
    break
done
exit $status
