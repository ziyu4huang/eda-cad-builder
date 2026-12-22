#!/usr/bin/env bash
# orfs-tune verifier — 自造的 ORFS flow 調優題(時序 / 面積;依據 ORFS-Agent 的任務形態)。
# 參數由 ab.py 以 env 傳入:AB_TB(taskpack/private/tune.json,唯讀絕對路徑;其目錄上兩層 =
#   taskpack 目錄)/ AB_TOP(設計名)/ AB_DUTS(solution/config.mk;相對 rundir = cwd)/
#   AB_LOG / AB_METRIC(可選)。
# 實作 = tools/agentbench/orfs_tune_verifier.py。退出碼:0 = PASS、1 = FAIL、2 = HARNESS。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
: "${AB_TB:?}" "${AB_TOP:?}"
SOL="${AB_DUTS:-solution/config.mk}"
TP="$(cd "$(dirname "$AB_TB")/.." && pwd)"
exec "$REPO/output/stage/bin/python3" "$REPO/tools/agentbench/orfs_tune_verifier.py" "$TP" "$SOL"
