#!/usr/bin/env bash
# make_fveval_taskpack.sh —(鐵則 3)FVEval dataset 快取 → 轉錄 committed taskpack。
#
# 來源:NVlabs/FVEval(Apache-2.0)@ vendor/src/fveval-fixture/(PIN.txt;audit 對
# *-fixture 免 MANIFEST);成品 commit 進 repo,離線端零觸網。
#
# 上游評分 = Jasper(商用形式工具)的 Property Equivalence Check(加密 app
# tool_scripts/pec/pec.tcle)。本轉錄 = 開源機判重實作:yosys/sby(smtbmc z3,
# mode prove = BMC+歸納無界證明)檢查「agent 斷言 ⇔ 參考斷言」兩方向蘊含
# (tools/agentbench/fveval_verifier.py;支援片段與 fail-closed 政策見
# tools/agentbench/fveval_desugar.py 檔頭註解)。
#
# 收錄面(分層判決):
#   nl2sva_machine / nl2sva_human — ref 落在 PEC 支援片段內者轉錄(片段外 =
#   靜態拒收留痕:## 序列、$past>1、上游括號不平衡資料缺陷、TB yosys 解析失敗等)。
#   design2sva — 不收:無參考解(證明面而非等價面)+ 上游 TB 以 `bind` 掛載
#   (本工具鏈 yosys 不支援 bind,需語義改寫屬共用轉錄層工程)+ 大位寬 pipeline
#   設計的歸納收斂未標定。證據與探針見 _builds/dispatch/report.md。
#
# 用法:tools/make_fveval_taskpack.sh [--check] [--selftest]
#   --check    = 只對照不寫(既有 pack 須 byte-identical;換 cwd 重跑亦須一致)
#   --selftest = 動態雙向自檢:每題官方參考解必 PASS、決定性突變必 FAIL;
#                DYNAMIC_REJECT 表內題重轉錄必仍失敗(驗表新鮮度)
#
# 決定性:題目依 CSV 逐行 + task_id 排序;同快取重跑必 byte-identical。
set -e
REPO="$(cd "$(dirname "$0")/.." && pwd)"
CACHE="$REPO/vendor/src/fveval-fixture"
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
    echo "fveval fixture cache missing: $CACHE" >&2
    exit 1
fi
bash -c 'set -e; source "'"$REPO"'/builder/common.sh"; export PATH="$STAGE_ROOT/bin:$PATH";
    cd "'"$REPO"'";
    "$STAGE_ROOT/bin/python3" tools/agentbench/fveval_transcribe.py \
        --fixture vendor/src/fveval-fixture --out tools/agentbench/taskpack '"${EXTRA[@]+"${EXTRA[@]}"}"'
'
