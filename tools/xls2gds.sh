#!/usr/bin/env bash
# xls2gds.sh — MVP spec → GDS 全鏈(XLS HLS 前端 + yosys 綜合 + OpenROAD P&R)
#
#   tools/xls2gds.sh <spec.dslx> <top_fn> <work_dir> [tb.v]
#
# 流程:
#   1. ir_converter_main  — DSLX spec → XLS IR(--dslx_stdlib_path 指向 stage)
#   2. opt_main           — IR 優化(default pipeline)
#   3. codegen_main       — IR → combinational Verilog(--module_name=<top>)
#   4. iverilog           —(可選;給 tb.v 時)self-checking 模擬
#   5. yosys              — asap7 綜合(dfflibmap+abc+hilomap;常數 → tie cell,
#                           否則 detailed_route 拒絕 — 見 docs/pitfalls.md DRT-0305)
#   6. openroad           — floorplan/place/route(tests/xls/pnr_mac_flow.tcl 為例;
#                           組合邏輯無 CTS)
#   7. def2gds.py         — routed DEF → GDSII(tools/def2gds.py;MVP 邊界見該檔頭註)
#
# 產物(<work_dir> 下):<top>.ir / .opt.ir / .v / <top>_synth.v / <top>_out.def /
#   <top>_drc.rpt / <top>.gds
set -euo pipefail
cd "$(dirname "$0")/.."
source builder/common.sh
export PATH="$STAGE_ROOT/bin:$PATH"

spec=$1; top=$2; work=$3; tb=${4:-}
[ -f "$spec" ] || die "spec 不存在:$spec"
[ -n "${tb:-}" ] && [ ! -f "$tb" ] && die "tb 不存在:$tb"
mkdir -p "$work"

STAGE="$STAGE_ROOT"
LIBS="$REPO_ROOT/tests/pnr"

log "xls2gds: spec=$spec top=$top work=$work"

# ---- 1-3:XLS HLS 前端 --------------------------------------------------------
"$STAGE/bin/ir_converter_main" \
    --dslx_stdlib_path="$STAGE/share/xls/dslx/stdlib" \
    --top="$top" "$spec" > "$work/$top.ir"
"$STAGE/bin/opt_main" "$work/$top.ir" > "$work/$top.opt.ir"
"$STAGE/bin/codegen_main" --generator=combinational --module_name="$top" \
    --output_verilog_path="$work/$top.v" "$work/$top.opt.ir"
step "xls: Verilog 產出 $work/$top.v"

# ---- 4:模擬驗證(可選)--------------------------------------------------------
if [ -n "${tb:-}" ]; then
    iverilog -g2012 -o "$work/$top.sim" "$work/$top.v" "$tb"
    vvp "$work/$top.sim"
fi

# ---- 5:綜合(asap7;尾端必帶 hilomap — pitfalls DRT-0305)----------------------
# -sv:codegen 的 Verilog function(lint_off MULTIPLY)需 SV 讀取;
# opt_clean -purge:清 function 展開殘留的死 wire;rename -enumerate:跳脫
# 識別字元含 '/'(路徑)會讓 OpenROAD reader syntax error → 統一編號改名
yosys -p "read_verilog -sv $work/$top.v; synth -top $top -flatten; \
opt_clean -purge; rename -enumerate; \
dfflibmap -liberty $LIBS/asap7_pnr_seq_ss.lib; \
abc -liberty $LIBS/asap7_pnr_cells_ss.lib; \
hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L; \
clean; write_verilog -noattr $work/${top}_synth.v"
[ -s "$work/${top}_synth.v" ] || die "yosys 綜合產物為空"
step "yosys: netlist $work/${top}_synth.v"

# ---- 6:P&R(routed DEF;組合邏輯無 CTS)----------------------------------------
WORK_DIR="$work" REPO_ROOT="$REPO_ROOT" \
    NETLIST="$work/${top}_synth.v" TOP="$top" \
    DRC_RPT="$work/${top}_drc.rpt" DEF_OUT="$work/${top}_out.def" \
    "$STAGE/bin/openroad" -no_init -exit "$REPO_ROOT/tests/xls/pnr_comb_flow.tcl" \
    2>&1 | sed 's/^/  /' || true
[ -s "$work/${top}_out.def" ] || die "P&R 產物(routed DEF)不存在"
step "openroad: routed DEF $work/${top}_out.def"

# DRC 報告:零 violation = 空檔(pitfalls 慣例)
if [ -f "$work/${top}_drc.rpt" ] && [ -s "$work/${top}_drc.rpt" ]; then
    log "DRC violations:"
    sed 's/^/  /' "$work/${top}_drc.rpt"
else
    log "DRC: 零 violation"
fi

# ---- 7:GDS -------------------------------------------------------------------
"$STAGE/bin/python3" "$REPO_ROOT/tools/def2gds.py" \
    --cell-name="$top" \
    "$LIBS/asap7_tech_1x_201209.lef" "$work/${top}_out.def" "$work/$top.gds"
[ -s "$work/$top.gds" ] || die "GDS 產物為空"
log "GDS: $work/$top.gds ($(wc -c < "$work/$top.gds") bytes)"
log "xls2gds 完成 — spec → GDS 全鏈 OK"
