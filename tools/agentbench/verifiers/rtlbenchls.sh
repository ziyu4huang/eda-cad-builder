#!/usr/bin/env bash
# rtlbenchls verifier — RTL-BenchLS(Direct 1.1 / 2.1 / 3.1)的官方評分器原文執行。
# 參數由 ab.py 以 env 傳入:AB_TB(taskpack/private/case.json,唯讀絕對路徑;其目錄上兩層 =
#   taskpack 目錄)/ AB_DUTS(solution/design.v)/ AB_LOG / AB_METRIC(可選)。cwd = rundir。
# 實作 = tools/agentbench/rtlbenchls_verifier.py(fixture vendor/src/rtlbenchls-fixture;
# yosys 走 tools/agentbench/rtlbenchls-shim/ 以使用內建 read_slang)。
# 退出碼:0 = PASS、1 = FAIL、2 = HARNESS。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
: "${AB_TB:?}"
SOL="${AB_DUTS:-solution/design.v}"   # 相對 rundir(cwd)
TP="$(cd "$(dirname "$AB_TB")/.." && pwd)"
exec "$REPO/output/stage/bin/python3" -B "$REPO/tools/agentbench/rtlbenchls_verifier.py" "$TP" "$SOL"
