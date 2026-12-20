#!/bin/bash
# CorrectBench taskpack 產生器(鐵則 3;2026-12-20 收錄)
# 用法:
#   tools/make_correctbench_taskpack.sh            # 轉錄(S0 單元自檢恆開)
#   tools/make_correctbench_taskpack.sh --check    # 重算 + 逐位元組對照
#   tools/make_correctbench_taskpack.sh --selftest # S0 + 動態三層自檢(正控/負控/stub 掃描/拒收表)
# 需 stage 環境:bash -c 'set -e; source builder/common.sh; export PATH="$STAGE_ROOT/bin:$PATH";
#                          tools/make_correctbench_taskpack.sh …'
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$REPO"

source builder/common.sh 2>/dev/null || true
export PATH="$STAGE_ROOT/bin:$PATH"
PY="$STAGE_ROOT/bin/python3"
[ -x "$PY" ] || PY=python3

mode=transcribe
case "${1:-}" in
  ""|transcribe) mode=transcribe ;;
  --check) mode=check ;;
  --selftest) mode=selftest ;;
  *) echo "用法:$0 [--check|--selftest]"; exit 2 ;;
esac

FIX="vendor/src/correctbench-fixture"
PACK="tools/agentbench/taskpack/correctbench"

[ -f "$FIX/PIN.txt" ] || { echo "缺來源快取 $FIX/PIN.txt"; exit 2; }

case "$mode" in
  transcribe)
    "$PY" tools/agentbench/correctbench_transcribe.py --fixture "$FIX" --out "$PACK"
    ;;
  check)
    "$PY" tools/agentbench/correctbench_transcribe.py --fixture "$FIX" --out "$PACK" --check
    # 換一個 cwd 再跑一次(--check 的 cwd 無關性)
    (cd "$REPO/tools" && "$PY" agentbench/correctbench_transcribe.py \
        --fixture "../$FIX" --out "../$PACK" --check)
    ;;
  selftest)
    "$PY" tools/agentbench/correctbench_selftest.py --pack "$PACK" --fixture "$FIX"
    ;;
esac
