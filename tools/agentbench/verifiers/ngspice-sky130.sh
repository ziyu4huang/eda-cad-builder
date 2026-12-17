#!/usr/bin/env bash
# ngspice-sky130 verifier — ADB(Analog Design Bench)轉錄題的隔離驗證。
# 契約(= 官方 verifier 容器的外層):taskpack private/ ≡ 容器 /app/analog_arena_tests
# (+ gate.sh ≡ /tests/test.sh、bin/ ≡ /usr/local/bin)。verifier 把容器路徑以 env 接上
# host 沙箱,執行官方 gate — 結構閘(官方 check_circuit.py 原文,逐題旗標在 gate.sh)
# → verify.py 轉錄(電氣簽核)— 再讀官方產物 reward.json 判定:
#   solved ⇔ tests_passed == tests_total(官方定義;partial 僅診斷,不算 pass)。
# log 行(分類依據 = ab.py _classify_metric):
#   PASS checks=n/n partial=x               → pass
#   FAIL checks=k/n partial=x               → tb-fail(官方:未全過 = not solved)
#   INVALID_NETLIST: …                      → validity(交付不存在 / 空檔 / 官方結構段擋下:
#                                              面積檢查、官方 check_circuit.py)
#   HARNESS …                               → harness-error(reward.json 缺且 verifier
#                                              自身拋例外 = 量測管線壞,不得記分)
# 參數由 ab.py 以 env 傳入:AB_TB(private 目錄)/ AB_DUTS / AB_LOG / AB_EXPECT;
#   AB_METRIC(可選)= metric 層 JSON 輸出路徑(value = 官方 partial)。
# 隔離:private/ 先複製進沙箱(官方 /app 可寫 — 不讓 verifier 寫回 taskpack);
# HOME / 工作目錄 / 輸出全在 mktemp 沙箱,完了即刪。
# 執行契約:由 ab.py 在 stage 環境下呼叫;PATH 前綴 = stage bin。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
PY="$STAGE_BIN/python3"
ADB_DIR="$REPO/tools/agentbench/verifiers/adb"   # 官方 /opt/analog-arena(checker 原文)
: "${AB_TB:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob)
NET="$(echo $AB_DUTS | awk '{print $1}')"
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-adb.XXXXXX")"
trap 'rm -rf "$W"' EXIT
mkdir -p "$W/out" "$W/home" "$W/tmp" "$W/work" "$W/tests"
cp -R "$AB_TB"/. "$W/tests/"

if [ ! -s "$NET" ]; then
    { echo "INVALID_NETLIST: 交付網表不存在或空檔(官方 deliverable = /app/circuit.spi)"
      echo "FAIL struct-gate"; } >> "$AB_LOG"
    exit 1
fi
# ADB 題型用連續模型(官方 verifier = /opt/sky130/continuous):超寬裝置無箱可查
# (binned lib 會 "could not find a valid modelname");PDK 樹內建 combined/continuous
# 面照搬其形,缺時退回標準 binned lib(小幾何題仍可跑)
PDK_ROOT="$REPO/output/stage/share/pdk/sky130/sky130A"
PDK_LIB="$PDK_ROOT/libs.tech/combined/continuous/sky130.lib.spice"
[ -f "$PDK_LIB" ] || PDK_LIB="$PDK_ROOT/libs.tech/ngspice/sky130.lib.spice"
[ -f "$PDK_LIB" ] || { echo "HARNESS sky130 ngspice corner lib 缺(pdk-sky130 external)" >> "$AB_LOG"; exit 1; }
[ -x "$W/tests/gate.sh" ] || { echo "HARNESS private/gate.sh 缺或不可執行(taskpack 轉錄缺損)" >> "$AB_LOG"; exit 1; }
[ -f "$ADB_DIR/check_circuit.py" ] || { echo "HARNESS 官方 check_circuit.py 缺(verifiers/adb)" >> "$AB_LOG"; exit 1; }
# 官方 test.sh 是否含結構閘步驟(45/46 題有;官方 current-starved-ring-vco 的 test.sh 本來
# 就沒有)→ 判定層只在有這一步時才以「checker 通過行」推論結構段結果
HAS_CHECKER=0; grep -q '"\$ADB_CHECKER"' "$W/tests/gate.sh" && HAS_CHECKER=1

export HOME="$W/home"                                # 官方 HOME=/root(.spiceinit)
export ADB_HOME="$W/home" ADB_OUT="$W/out" ADB_TMP="$W/tmp"
export ADB_TESTS="$W/tests" ADB_CHECKS="$W/tests/checks.py"
export ADB_CHECKER="$ADB_DIR/check_circuit.py" ADB_SOLUTION="$NET"
export ADB_MODEL="$PDK_LIB" ADB_PDK_ROOT="$PDK_ROOT"
# 容器路徑解析層(tool boundary):官方 deck 裡未經 verify.py 替換的容器路徑(官方靠
# 容器檔案系統解析)由 verifiers/adb/ngspice shim 在交給真 ngspice 前改寫
export ADB_REAL_NGSPICE="$STAGE_BIN/ngspice" ADB_PYTHON="$PY"
export ADB_NGSPICE="$ADB_DIR/ngspice" NGSPICE="$ADB_DIR/ngspice"
export PYTHONDONTWRITEBYTECODE=1
export PATH="$ADB_DIR:$STAGE_BIN:$PATH"

# 官方 gate(test.sh 轉錄;自帶 shebang / trap fail-closed / fail-closed 預設 reward)
( cd "$W/work" && "$W/tests/gate.sh" ) >> "$AB_LOG" 2>&1 || true

# ── 判定(verifiers/adb/judge.py;恆開自檢 = judge.py --selfcheck):讀官方 reward.json ──
# 50 題的統一最終訊號;結構段結果以官方 checker 的通過行為準(細節見 judge.py 表頭)
"$PY" "$ADB_DIR/judge.py" "$W/out/reward.json" "$AB_LOG" "${AB_METRIC:-}" - "$HAS_CHECKER"
