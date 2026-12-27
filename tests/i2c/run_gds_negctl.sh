#!/usr/bin/env bash
# tests/i2c/run_gds_negctl.sh — negative controls for the GDS signoff judges (gds_judge.sh)
#
#   tests/i2c/run_gds_negctl.sh <orfs-work-dir of a PASSING sv run> <work_dir>
#
# Every judge must be seen red on a corrupted artefact of a real run (the passing
# run's products are copied into <work_dir>; the original is not touched):
#   lvs-broken     one instance deleted from the gate-level netlist  -> judge_lvs FAIL (netgen rc is still 0)
#   wns-negative   finish report with wns max -0.05                  -> judge_wns FAIL
#   wns-nonnumeric finish report "wns max" (no value; the 2026-12-20 false-green shape) -> judge_wns FAIL
#   drc-counted    drc.log with "DRC-VIOLATIONS: 3"                  -> judge_drc FAIL
#   drc-empty      no DRC-VIOLATIONS line at all                     -> judge_drc FAIL
#   flow-nogds     make rc 0 but no GDS file                         -> judge_flow FAIL
#   flow-badconfig make with a VERILOG_FILES entry that does not exist (fails at synth, seconds) -> judge_flow FAIL
# Exit 0 only when every judge is RED.
set -uo pipefail
cd "$(dirname "$0")/../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
case "$(uname)" in Darwin) export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}" ;; *) export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}" ;; esac
source tests/i2c/gds_judge.sh
OW_SRC=${1:?passing orfs work dir}; work=${2:?work dir}
mkdir -p "$work"; work="$(cd "$work" && pwd)"; status=0
PDK_ROOT="$STAGE_ROOT/share/pdk"
TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech"
report () { if [ "$2" -ne 0 ]; then printf 'GNEGCTL %-14s RED | %s\n' "$1" "${3:-}"; else printf 'GNEGCTL %-14s GREEN (judge not discriminating!)\n' "$1"; status=1; fi; }

# lvs-broken: netlist side loses one instance
L="$work/lvs"; mkdir -p "$L"; cp "$OW_SRC/i2c_master_bb.spice" "$OW_SRC/gate_nb.cdl" "$L/"
first=$(grep -m1 '^X' "$L/gate_nb.cdl")
grep -v -x -F -- "$first" "$L/gate_nb.cdl" > "$L/gate_nb_broken.cdl" && mv "$L/gate_nb_broken.cdl" "$L/gate_nb.cdl"
( cd "$L" && LVS_LAY="$L/i2c_master_bb.spice" LVS_SCH="$L/gate_nb.cdl" TOP=i2c_master \
    PDK_NETGEN_SETUP="$PDK_ROOT/sky130/sky130A/libs.tech/netgen/sky130A_setup.tcl" LVS_LOG="$L/lvs.log" \
    netgen-lvs -batch source "$REPO_ROOT/tests/orfs/signoff_lvs.tcl" > lvs.out 2>&1 )
judge_lvs "$L/lvs.out" "$L/lvs.log"; report lvs-broken $? "($(grep -h -m1 -o 'Netlists do not match' "$L/lvs.out" "$L/lvs.log" 2>/dev/null); netgen rc=$?)"

# wns
printf 'finish report_wns\n---------------------------------------\nwns max -0.05\n' > "$work/wns_neg.rpt"
judge_wns "$work/wns_neg.rpt"; report wns-negative $?
printf 'finish report_wns\n---------------------------------------\nwns max\n' > "$work/wns_nonnum.rpt"
judge_wns "$work/wns_nonnum.rpt"; report wns-nonnumeric $?

# drc
printf 'DRC-VIOLATIONS: 3\n' > "$work/drc_counted.log"; judge_drc "$work/drc_counted.log"; report drc-counted $?
: > "$work/drc_empty.log";                           judge_drc "$work/drc_empty.log";    report drc-empty $?

# flow: no GDS
judge_flow "$work/does-not-exist.gds" 0; report flow-nogds $?
# flow: broken config (fails at synth)
export YOSYS_EXE="$STAGE_ROOT/bin/yosys" OPENROAD_EXE="$STAGE_ROOT/bin/openroad" OPENSTA_EXE="$STAGE_ROOT/bin/sta"
export KLAYOUT_CMD="$STAGE_ROOT/bin/klayout" KLAYOUT_EXE="$STAGE_ROOT/bin/klayout"
cat > "$work/bad_config.mk" <<MK
export DESIGN_NICKNAME = i2c-bad
export DESIGN_NAME     = i2c_master
export PLATFORM        = sky130hd
export VERILOG_FILES = $work/no-such-file.v
export SDC_FILE      = $STAGE_ROOT/share/orfs/flow/designs/sky130hd/i2c-sv/constraint.sdc
export CORE_UTILIZATION = 40
export TNS_END_PERCENT = 100
MK
BW="$work/bad-flow"; mkdir -p "$BW"
( cd "$STAGE_ROOT/share/orfs/flow" && WORK_HOME="$BW" make DESIGN_CONFIG="$work/bad_config.mk" all gds "$BW/x.cdl" ) > "$BW/flow.log" 2>&1
mrc=$?
judge_flow "$BW/results/sky130hd/i2c-bad/base/6_final.gds" "$mrc"; report flow-badconfig $? "(make rc=$mrc)"
exit $status
