#!/usr/bin/env bash
# tests/i2c/run_gds.sh — RTL → GDS + signoff for one I2C variant on ORFS sky130hd
#
#   tests/i2c/run_gds.sh <sv|xls> <work_dir>
#
# Same chain as .agents/skills/eda-rtl2gds (gcd / Ibex baselines):
#   make … all gds (WORK_HOME isolated) → KLayout readback → Magic DRC → netgen LVS
#   → WNS from reports/…/6_finish.rpt (finish report_wns, 3rd column, ≥ 0 — the
#   false-green fix of 2026-12-20). Gates (one "GATE <name>: PASS|FAIL" line each;
#   exit 0 only when all pass): flow  gds-readback  drc  lvs  wns.
#   Last line: "QOR <variant> stdcells= area_um2= wns=" for the sv-vs-xls table.
# xls: the kernel is generated into <work_dir>/xls first and I2C_XLS_DIR exported for make.
set -uo pipefail
cd "$(dirname "$0")/../.."
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
case "$(uname)" in Darwin) export DYLD_LIBRARY_PATH="$STAGE_ROOT/lib:${DYLD_LIBRARY_PATH:-}" ;; *) export LD_LIBRARY_PATH="$STAGE_ROOT/lib:${LD_LIBRARY_PATH:-}" ;; esac

variant=${1:?variant sv|xls}
work=${2:?work dir}
I2C_XLS_DIR=""
case "$variant" in
    sv)  DESIGN=i2c-sv ;;
    xls) DESIGN=i2c-xls
         tests/i2c/xls/gen.sh "$work/xls" i2c_next || { echo "GATE flow: FAIL (xls generation)"; exit 1; }
         I2C_XLS_DIR="$(cd "$work/xls" && pwd)"; export I2C_XLS_DIR ;;
    *)   die "unknown variant: $variant" ;;
esac
mkdir -p "$work"; work="$(cd "$work" && pwd)"

OW="$work/orfs-work"; mkdir -p "$OW"
OF="$STAGE_ROOT/share/orfs/flow"
export YOSYS_EXE="$STAGE_ROOT/bin/yosys" OPENROAD_EXE="$STAGE_ROOT/bin/openroad" OPENSTA_EXE="$STAGE_ROOT/bin/sta"
export KLAYOUT_CMD="$STAGE_ROOT/bin/klayout" KLAYOUT_EXE="$STAGE_ROOT/bin/klayout" PDK_ROOT="$STAGE_ROOT/share/pdk"
TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech"
RES="$OW/results/sky130hd/$DESIGN/base"
RPT="$OW/reports/sky130hd/$DESIGN/base/6_finish.rpt"
source tests/i2c/gds_judge.sh
status=0
gate () { if [ "$2" -eq 0 ]; then echo "GATE $1: PASS${3:-}"; else echo "GATE $1: FAIL${3:-} (see $work)"; status=1; fi; }

# ---- flow -------------------------------------------------------------------------
( cd "$OF" && WORK_HOME="$OW" make DESIGN_CONFIG="designs/sky130hd/$DESIGN/config.mk" \
    all gds "$RES/6_final.cdl" ) > "$OW/flow.log" 2>&1
judge_flow "$RES/6_final.gds" "$?"; frc=$?
gate flow "$frc"
if [ $frc -ne 0 ]; then grep -E "Error|ERROR|\*\*\*" "$OW/flow.log" | head -5; exit $status; fi

# ---- GDS readback (klayout.db) ----------------------------------------------------
"$STAGE_ROOT/bin/python3" tests/orfs/gds_readback.py "$RES/6_final.gds" i2c_master 50 10 > "$OW/readback.log" 2>&1
gate gds-readback $? " ($(tail -1 "$OW/readback.log" | cut -c1-80))"

# ---- Magic DRC (stdin tcl; judge only the DRC-VIOLATIONS line) ----------------------
( cd "$OW" && GDS_FILE="$RES/6_final.gds" PDK_TECH="$TECH" TOP=i2c_master \
    magic -T "$TECH" -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_drc.tcl" > drc.log 2>&1 )
judge_drc "$OW/drc.log"; gate drc $? " ($(grep -m1 '^DRC-VIOLATIONS' "$OW/drc.log"))"

# ---- netgen LVS (gate level; judge only the log lines, never rc) --------------------
# lvs_prep.py <top> (argv[5]) writes <top>_bb.spice (layout side) + gate_nb.cdl (netlist side)
( cd "$OW" && GDS_FILE="$RES/6_final.gds" PDK_TECH="$TECH" TOP=i2c_master \
    magic -T "$TECH" -dnull -noconsole < "$REPO_ROOT/tests/orfs/signoff_extract.tcl" > extract.log 2>&1 )
"$STAGE_ROOT/bin/python3" "$REPO_ROOT/tests/orfs/lvs_prep.py" "$OW/i2c_master.spice" "$RES/6_final.cdl" \
    "$PDK_ROOT/sky130/sky130A/libs.ref/sky130_fd_sc_hd/cdl/sky130_fd_sc_hd.cdl" "$OW" i2c_master > "$OW/lvsprep.log" 2>&1
( cd "$OW" && LVS_LAY="$OW/i2c_master_bb.spice" LVS_SCH="$OW/gate_nb.cdl" TOP=i2c_master \
    PDK_NETGEN_SETUP="$PDK_ROOT/sky130/sky130A/libs.tech/netgen/sky130A_setup.tcl" LVS_LOG="$OW/lvs.log" \
    netgen-lvs -batch source "$REPO_ROOT/tests/orfs/signoff_lvs.tcl" > lvs.out 2>&1 )
judge_lvs "$OW/lvs.out" "$OW/lvs.log"; lvs_rc=$?
gate lvs "$lvs_rc" " ($(grep -h -m1 -o 'Netlists match uniquely[ a-z]*\|Netlists do not match' "$OW/lvs.out" "$OW/lvs.log" 2>/dev/null))"

# ---- WNS (6_finish.rpt: `wns max <value>`) -------------------------------------------
WNS=$(wns_value "$RPT")
judge_wns "$RPT"; wns_rc=$?
gate wns "$wns_rc" " (wns=$WNS)"

# ---- QoR (std cells / area / wns) for the sv-vs-xls table ----------------------------
"$STAGE_ROOT/bin/python3" - "$OW/logs/sky130hd/$DESIGN/base/6_report.json" "$variant" "$WNS" <<'PY'
import json, sys
r = json.load(open(sys.argv[1]))
g = lambda k: r.get("finish__" + k, "?")
print("QOR %s stdcells=%s area_um2=%s wns=%s" % (
    sys.argv[2], g("design__instance__count__stdcell"), g("design__instance__area__stdcell"), sys.argv[3]))
PY
exit $status
