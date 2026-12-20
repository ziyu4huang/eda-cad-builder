#!/usr/bin/env bash
# fveval-pec verifier — Property Equivalence Check on yosys/sby(agent 斷言 ⇔ 參考斷言,
# 兩方向無界證明;實作 = tools/agentbench/fveval_verifier.py)。
# 參數由 ab.py 以 env 傳入:AB_TB(private/task.sv → 反推 taskpack 目錄)/ AB_DUTS
#   (solution/assertion.sva)/ AB_LOG / AB_METRIC(可選)。verifier 的 cwd 是 rundir,
#   所以 taskpack 目錄一律由 AB_TB 的絕對路徑推得,不吃 cwd。
# 退出碼:0 = PASS;其他 = FAIL / HARNESS(判定行由 python 端寫 stdout,ab.py 判讀)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
export PATH="$STAGE_BIN:$PATH"                      # sby / yosys / z3 在 stage
: "${AB_TB:?}" "${AB_DUTS:?}"
TP="$(cd "$(dirname "$AB_TB")/.." && pwd)"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob);本 verifier 只收單檔
SOL="$(echo $AB_DUTS | awk '{print $1}')"
exec "$STAGE_BIN/python3" "$REPO/tools/agentbench/fveval_verifier.py" "$TP" "$SOL"
