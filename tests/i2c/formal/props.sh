#!/usr/bin/env bash
# tests/i2c/formal/props.sh — safety properties (props.sby) on either kernel
#
#   tests/i2c/formal/props.sh <work_dir> [sv|xls]
#
# Pass criterion: "successful proof by k-induction". Exit 0 only then.
set -uo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
work=${1:?work dir}; variant=${2:-sv}; mkdir -p "$work"; work="$(cd "$work" && pwd)"
case "$variant" in
    sv)  kernel="$REPO_ROOT/tests/i2c/rtl/i2c_next.v"; extra=""; rd="read -formal" ;;
    xls) rm -f "$work/i2c_next_xls.v"; tests/i2c/xls/gen.sh "$work" i2c_next_xls > "$work/gen.log" 2>&1 || { echo "props: xls generation failed"; exit 1; }
         kernel="$REPO_ROOT/tests/i2c/xls/shell/i2c_next_named.v"   # named-port adapter around the generated kernel
         extra="$work/i2c_next_xls.v"; rd="read -formal" ;;
    *)   die "variant sv|xls" ;;
esac
# work copy of props.sby with the kernel by absolute path (mirror of the committed template)
extra_read=""; extra_file=""
[ -n "$extra" ] && { extra_read="read -formal -sv $extra"; extra_file="$extra"; }
cat > "$work/props.sby" <<SBY
[options]
mode prove
depth 24

[engines]
smtbmc yices

[script]
$extra_read
$rd $kernel
read -formal $REPO_ROOT/tests/i2c/formal/props_wrapper.v
prep -top props_wrapper

[files]
$extra_file
$kernel
$REPO_ROOT/tests/i2c/formal/props_wrapper.v
SBY
( cd "$REPO_ROOT" && sby -f -d "$work/sby" "$work/props.sby" > "$work/props.log" 2>&1 )
if grep -q 'successful proof by k-induction' "$work/props.log"; then
    echo "PROPS $variant: PROVEN ($(grep -c 'yosys-smt2-assert' "$work"/sby/model/design_smt2.smt2 2>/dev/null) asserts)"
    exit 0
fi
echo "PROPS $variant: NOT PROVEN (see $work/props.log)"
grep -m3 -E 'Assert failed|ERROR' "$work/props.log"
exit 1
