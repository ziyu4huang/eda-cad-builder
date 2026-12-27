#!/usr/bin/env bash
# tests/i2c/formal/equiv.sh — sv ≡ xls equivalence proof (equiv.sby)
#
#   tests/i2c/formal/equiv.sh <work_dir> [SPEC]       (SPEC: alternative DSLX spec, for negative controls)
#
# Generates the xls kernel as module i2c_next_ref, then proves equiv_miter with sby.
# Pass criterion: "successful proof by k-induction" in the log. Exit 0 only then.
set -uo pipefail
cd "$(dirname "$0")/../../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
work=${1:?work dir}; mkdir -p "$work"; work="$(cd "$work" && pwd)"
SPEC=${2:-tests/i2c/xls/spec/i2c_next.x}
rm -f "$work/i2c_next_ref.v"
SPEC="$SPEC" tests/i2c/xls/gen.sh "$work" i2c_next_ref > "$work/gen.log" 2>&1 || { echo "equiv: kernel generation failed (see $work/gen.log)"; exit 1; }
# sby resolves [files] against the cwd; the generated kernel lives in the work dir, so the
# work copy of the template (tests/i2c/formal/equiv.sby) names it by absolute path
cat > "$work/equiv.sby" <<SBY
[options]
mode prove
depth 4

[engines]
smtbmc yices

[script]
read -formal $REPO_ROOT/tests/i2c/rtl/i2c_next.v
read -formal -sv $work/i2c_next_ref.v
read -formal $REPO_ROOT/tests/i2c/formal/equiv_miter.v
prep -top equiv_miter

[files]
$REPO_ROOT/tests/i2c/rtl/i2c_next.v
$work/i2c_next_ref.v
$REPO_ROOT/tests/i2c/formal/equiv_miter.v
SBY
( cd "$REPO_ROOT" && sby -f -d "$work/sby" "$work/equiv.sby" > "$work/equiv.log" 2>&1 )
if grep -q 'successful proof by k-induction' "$work/equiv.log"; then
    echo "EQUIV sv=xls: PROVEN ($(grep -m1 -o 'Trying induction in step [0-9]*' "$work/equiv.log" | tail -1))"
    exit 0
fi
echo "EQUIV sv=xls: NOT PROVEN (see $work/equiv.log)"
grep -m3 -E 'Assert failed|returned' "$work/equiv.log"
exit 1
