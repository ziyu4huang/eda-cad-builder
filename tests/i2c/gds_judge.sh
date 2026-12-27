# tests/i2c/gds_judge.sh — signoff judges shared by run_gds.sh (gate) and run_gds_negctl.sh (negative controls)
# Source this file. Each judge returns 0 only on its explicit pass line; never trusts a tool's rc.
#   judge_flow   <gds> <make_rc>            -> GDS non-empty and rc 0
#   judge_drc    <drc.log>                  -> a line exactly "DRC-VIOLATIONS: 0" (drc count total is unreliable)
#   judge_lvs    <lvs.out> <lvs.log>        -> "Netlists match uniquely" (port errors acceptable) and no mismatch
#   judge_wns    <6_finish.rpt>             -> "wns max <v>" with v numeric and >= 0 (3rd column; the 2026-12-20 false-green fix)
judge_flow() { [ "$2" -eq 0 ] && [ -s "$1" ]; }
judge_drc()  { grep -q "^DRC-VIOLATIONS: 0$" "$1" 2>/dev/null; }
judge_lvs()  { grep -h -q "Netlists match uniquely" "$1" "$2" 2>/dev/null && ! grep -h -q "Netlists do not match" "$1" "$2" 2>/dev/null; }
judge_wns()  {
    local w; w=$(awk '/finish report_wns/{f=1;next} f&&$1=="wns"{print $3;exit}' "$1" 2>/dev/null)
    [ -n "$w" ] && echo "$w" | grep -qE '^[-+]?[0-9]+([.][0-9]+)?$' && awk -v w="$w" 'BEGIN{exit !(w+0>=0)}'
}
wns_value() { awk '/finish report_wns/{f=1;next} f&&$1=="wns"{print $3;exit}' "$1" 2>/dev/null; }
