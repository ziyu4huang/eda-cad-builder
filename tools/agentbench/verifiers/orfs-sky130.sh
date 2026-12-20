#!/usr/bin/env bash
# orfs-sky130 verifier — CLOSER 格式自建後端題(AB3):ORFS sky130hd 全流程
# (synth→P&R→GDS)+ Magic DRC + 時序閘,判「後端配置能否收斂」。
# 參數由 ab.py 以 env 傳入:
#   AB_TOP   = 設計 toplevel(= ORFS DESIGN_NAME)
#   AB_DUTS  = agent 產物(solution/config.mk;ab.py 已展開 glob)
#   AB_SRCS  = 固定輸入(空白分隔絕對路徑;第一項 = 題目的 base config.mk,
#              第二項(若有)= 題目 constraint.sdc — 由 task.yaml srcs 欄給)
#   AB_LOG   = log 路徑;AB_EXPECT = 成功行 regex(預設 ^CLOSE gates=3/3)
# agent 契約:solution/config.mk 只准白名單 ORFS 變數的 `export KEY = VALUE`
# 行(逐行驗,白名單外 = 直接 FAIL — 防 SDC 鬆綁自肥:constraint.sdc 不在
# agent 交付面)。verifier 組裝 = base config(注入違規)+ agent 覆寫行,
# WORK_HOME 隔離跑 make all gds,再對產物判三閘:
#   G1 flow 完成(6_final.gds 存在)
#   G2 Magic DRC(sky130A)零違規
#   G3 WNS ≥ 0(6_finish.rpt 的 report_wns 段;OpenSTA 官方指標)
# 成功行:CLOSE gates=3/3 wns=<v> drc=0(wns 一併記錄供分數檔對照)
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$(cd "$REPO/output/stage/bin" && pwd)"
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
: "${AB_TOP:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
OF="$REPO/output/stage/share/orfs/flow"
[ -d "$OF" ] || { echo "ORFS flow 未佈入(share/orfs)— 跑 builder/orfs.sh" >&2; exit 1; }
PDK_ROOT="$REPO/output/stage/share/pdk"
BASE_CFG="$(echo $AB_SRCS | awk '{print $1}')"
SDC_FILE="$(echo $AB_SRCS | awk '{print $2}')"
[ -f "$BASE_CFG" ] || { echo "AB_SRCS 第一項需為 base config.mk" >&2; exit 1; }
AGENT_CFG="$(echo $AB_DUTS | awk '{print $1}')"
[ -f "$AGENT_CFG" ] || { echo "solution/config.mk 不存在" >&2; exit 1; }

# ── agent config 白名單驗證(防 SDC 鬆綁 / 非法變數)──────────────────────
# regex 用 [[:space:]] 不用 \s(BSD grep 不支援 \s — darwin/linux 差異)
bad=$(grep -vE '^[[:space:]]*(#.*)?$' "$AGENT_CFG" | grep -vE \
    '^[[:space:]]*export[[:space:]]+(CORE_UTILIZATION|PLACE_DENSITY|TNS_END_PERCENT|SWAP_ARITH_OPERATORS|CORE_ASPECT_RATIO|PLACE_SLIDE_MARGIN)[[:space:]]*=[[:space:]]*[[:alnum:].]+[[:space:]]*$' || true)
if [ -n "$bad" ]; then
    { echo "INVALID_CONFIG:白名單外行(只准 export {CORE_UTILIZATION,PLACE_DENSITY,TNS_END_PERCENT,SWAP_ARITH_OPERATORS,CORE_ASPECT_RATIO,PLACE_SLIDE_MARGIN} = 值):"; echo "$bad"; } >> "$AB_LOG"
    echo "FAIL gates=0/3 invalid-config" ; exit 1
fi

# ── 組裝 design config(base 違規 + agent 覆寫;constraint.sdc 固定)──────
DESIGN_DIR="$(cd "$(dirname "$BASE_CFG")" && pwd)"
mkdir -p "$W/design"
{
    echo "# assembled by orfs-sky130.sh:base(題目)+ agent 覆寫(末行勝)"
    echo "export DESIGN_NAME = $AB_TOP"
    echo "export PLATFORM    = sky130hd"
    echo "export VERILOG_FILES = $DESIGN_DIR/gcd.v"
    if [ -n "$SDC_FILE" ] && [ -f "$SDC_FILE" ]; then
        echo "export SDC_FILE = $SDC_FILE"
    fi
    cat "$BASE_CFG"
    echo "# --- agent overrides ---"
    cat "$AGENT_CFG"
} > "$W/design/config.mk"

# ── ORFS 全流程(WORK_HOME 隔離;environment 接線同 tools/verify.sh)──────
export YOSYS_EXE="$STAGE_BIN/yosys" OPENROAD_EXE="$STAGE_BIN/openroad"
export OPENSTA_EXE="$STAGE_BIN/sta"
export KLAYOUT_CMD="$STAGE_BIN/klayout" KLAYOUT_EXE="$STAGE_BIN/klayout"
export PATH="$STAGE_BIN:$PATH"
RES="$W/work/results/sky130hd/$AB_TOP/base"
RPT="$W/work/reports/sky130hd/$AB_TOP/base"
GDS="$RES/6_final.gds"
cd "$OF"
if ! ( WORK_HOME="$W/work" make DESIGN_CONFIG="$W/design/config.mk" \
        all gds "$RES/6_final.cdl" ) > "$W/flow.log" 2>&1; then
    tail -25 "$W/flow.log" >> "$AB_LOG"
    echo "FAIL gates=1/3 flow-incomplete(flow.log 末段見上)"
    exit 1
fi
FLOW_OK=0
[ -f "$GDS" ] && [ -f "$RES/6_final.cdl" ] && FLOW_OK=1
if [ "$FLOW_OK" -eq 0 ]; then
    { echo "flow 產物缺(gds/cdl)"; ls "$RES" 2>/dev/null; } >> "$AB_LOG"
    echo "FAIL gates=0/3 flow-incomplete"
    exit 1
fi

# ── G2:Magic DRC(sky130A;配方 = tools/verify.sh 同款)───────────────────
( cd "$W/work" && GDS_FILE="$GDS" \
    PDK_TECH="$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" TOP="$AB_TOP" \
    "$STAGE_BIN/magic" -T "$PDK_ROOT/sky130/sky130A/libs.tech/magic/sky130A.tech" \
    -dnull -noconsole < "$REPO/tests/orfs/signoff_drc.tcl" > "$W/drc.log" 2>&1 ) \
    || true
DRC_OK=0
grep -q "^DRC-VIOLATIONS: 0$" "$W/drc.log" && DRC_OK=1

# ── G3:WNS(6_finish.rpt 的 finish report_wns 段;OpenSTA 官方)───────────
WNS=""
if [ -f "$RPT/6_finish.rpt" ]; then
    # 報告格式 = `wns max -1.39`($1=wns $2=max $3=數值)。2026-12-20 前 print $2 → 取到字串
    # "max",下方 awk 把它 +0 成 0 → G3 恆過(假綠);取 $3 並要求是數值
    WNS=$(awk '/finish report_wns/{f=1;next} f&&$1=="wns"{print $3;exit}' "$RPT/6_finish.rpt")
fi
WNS_OK=0
if [ -n "$WNS" ] && echo "$WNS" | grep -qE '^[-+]?[0-9]+([.][0-9]+)?$'; then
    awk -v w="$WNS" 'BEGIN{exit !(w+0>=0)}' && WNS_OK=1
fi

echo "wns=$WNS drc_ok=$DRC_OK" >> "$AB_LOG"
GATES=$((FLOW_OK + DRC_OK + WNS_OK))
if [ "$GATES" -eq 3 ]; then
    v="CLOSE gates=3/3 wns=$WNS drc=0"
else
    v="FAIL gates=$GATES/3 wns=$WNS drc=$DRC_OK flow=$FLOW_OK"
    exit 1
fi
echo "$v" >> "$AB_LOG"
echo "$v"
