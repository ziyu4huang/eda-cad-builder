#!/usr/bin/env bash
# floorset-cost verifier — FloorSet-Lite(ICCAD 2026 contest 語義的開源重實作:硬約束可行 +
# HPWL / 面積對官方 baseline 的門檻 + soft violations;實作 = tools/agentbench/floorset_verifier.py)。
# 參數由 ab.py 以 env 傳入:AB_TB(public/case.json → 反推 taskpack 目錄)/ AB_DUTS
#   (solution/floorplan.json)/ AB_LOG / AB_METRIC(可選)。verifier 的 cwd 是 rundir,
#   所以 taskpack 目錄一律由 AB_TB 的絕對路徑推得。退出碼 0 = PASS、1 = FAIL、2 = HARNESS。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
: "${AB_TB:?}" "${AB_DUTS:?}"
TP="$(cd "$(dirname "$AB_TB")/.." && pwd)"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob);本 verifier 只收單檔
SOL="$(echo $AB_DUTS | awk '{print $1}')"
exec "$STAGE_BIN/python3" "$REPO/tools/agentbench/floorset_verifier.py" "$TP" "$SOL"
