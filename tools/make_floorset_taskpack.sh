#!/usr/bin/env bash
# make_floorset_taskpack.sh —(鐵則 3)FloorSet 快取 → 轉錄 committed taskpack。
#
# 來源:IntelLabs/FloorSet(代碼 Apache-2.0 / 資料集 CC BY 4.0)@
# vendor/src/floorset-fixture/(PIN.txt;audit 對 *-fixture 免 MANIFEST);
# 成品 commit 進 repo,離線端零觸網。
#
# 收錄面(分層判決):FloorSet 上游 = ML 訓練資料集(2M circuits)+ ICCAD 2026
# contest 評分框架。可收面 = LiteTensorDataTest 100 案例的 validation 面:agent
# 產出擺放 JSON,官方 evaluate_solution() 語義可完全程式機判(硬約束 + HPWL/面積
# + soft 約束;本 repo = 純 python/numpy 重實作,tools/agentbench/floorset_geom.py;
# stage 無 torch,讀取層 floorset_pth.py 自實作)。Prime 面 / 1M 訓練集不收
# (35 GB、無 agent 任務形態)。
#
# 用法:tools/make_floorset_taskpack.sh [--check] [--selftest]
#   --check    = 只對照不寫(既有 pack 須 byte-identical;換 cwd 重跑亦須一致)
#   --selftest = 動態雙向自檢:每題官方參考解必 PASS、重疊擺放必 FAIL、
#                缺交付必 FAIL;S0 單元自檢恆開(不過即中止)
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/floorset-fixture"
OUT="$REPO/tools/agentbench/taskpack"
EXTRA=()
for a in "$@"; do
    case "$a" in
        --check) EXTRA+=(--check) ;;
        --selftest) EXTRA+=(--selftest) ;;
        *) echo "unknown arg $a" >&2; exit 2 ;;
    esac
done
if [ ! -f "$CACHE/PIN.txt" ]; then
    echo "floorset fixture cache missing: $CACHE" >&2
    exit 1
fi
bash -c 'set -e; source "'"$REPO"'/builder/common.sh"; export PATH="$STAGE_ROOT/bin:$PATH";
    cd "'"$REPO"'";
    "$STAGE_ROOT/bin/python3" tools/agentbench/floorset_transcribe.py \
        --fixture vendor/src/floorset-fixture --out tools/agentbench/taskpack '"${EXTRA[@]+"${EXTRA[@]}"}"'
'
