#!/usr/bin/env bash
# orfs-tune verifier — 自造的 ORFS flow 調優題(時序 / 面積;依據 ORFS-Agent 的任務形態)。
# 參數由 ab.py 以 env 傳入:AB_TOP(設計名)/ AB_DUTS(solution/config.mk;ab.py 已展開 glob)/
#   AB_LOG / AB_METRIC(可選)。verifier 的 cwd 是 rundir,taskpack 目錄一律由 AB_DUTS 推得。
# 實作 = tools/agentbench/orfs_tune_verifier.py。退出碼:0 = PASS、1 = FAIL、2 = HARNESS。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
: "${AB_DUTS:?}" "${AB_TOP:?}"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob);本 verifier 只收單檔
SOL="$(echo $AB_DUTS | awk '{print $1}')"
TP="$(cd "$(dirname "$SOL")/.." && pwd)"
exec "$REPO/output/stage/bin/python3" "$REPO/tools/agentbench/orfs_tune_verifier.py" "$TP" "$SOL"
