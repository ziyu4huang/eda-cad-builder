#!/usr/bin/env bash
# netlistbench-oracle verifier — 重用 NetlistBench 上游官方 oracle(Apache-2.0;
# vendor/src/netlistbench-fixture/scripts/):edit 題 = 交付網表對期望網表的 IR 比對、
# equivalence 題 = 判定標籤比對、recognition 題 = 結構識別評分。
# 實作 = tools/agentbench/netlistbench_judge.py。參數由 ab.py 以 env 傳入:
#   AB_TB(private/oracle.json → 反推 taskpack 目錄)/ AB_DUTS(取第一個交付檔)/
#   AB_LOG / AB_METRIC(可選)。cwd = rundir;退出碼 0 = PASS、1 = FAIL、2 = HARNESS。
# 用 stage 的 python3(oracle 只依賴標準庫;不吃 PATH 上的系統 python)。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
: "${AB_TB:?}" "${AB_DUTS:?}"
exec "$REPO/output/stage/bin/python3" "$REPO/tools/agentbench/netlistbench_judge.py"
