#!/bin/bash
# make_netlistbench_taskpack.sh — NetlistBench → taskpack 決定性轉錄(鐵則 3)
# 用法:tools/make_netlistbench_taskpack.sh [--check] [--selftest] [--limit N]
#   (預設)     = 轉錄 2342 題 → tools/agentbench/taskpack/netlistbench/
#   --check     = 重算並逐位元組對照(byte-identical + 檔案清單 + exec bit)
#   --selftest  = 真 verifier 管線(ab.py _verify_pipeline)雙向自檢:
#                 官方參考解必 PASS、決定性負控與空交付必不 PASS
#   --limit N   = selftest 只跑前 N 題(煙囪用)
# verifier shim:tools/agentbench/verifiers/netlistbench-oracle.sh(薄殼)
# 判定核心:tools/agentbench/netlistbench_judge.py(官方 oracle 原樣重用)
set -euo pipefail
REPO="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PY="$REPO/output/stage/bin/python3"
[ -x "$PY" ] || { echo "stage python 不存在:$PY(先 tools/build.sh)" >&2; exit 2; }
OUT="$REPO/tools/agentbench/taskpack/netlistbench"

CHECK=0; SELFTEST=0; LIMIT=0
for a in "$@"; do
    case "$a" in
        --check) CHECK=1 ;;
        --selftest) SELFTEST=1 ;;
        --limit) LIMIT=-1 ;;
        -*) : ;;
        *) [ "$LIMIT" = -1 ] && LIMIT="$a" ;;
    esac
done

"$PY" "$REPO/tools/agentbench/netlistbench_transcribe.py" --out "$OUT" $([ "$CHECK" = 1 ] && echo --check)
[ "$SELFTEST" = 1 ] || exit 0

# ── 動態雙向自檢(ab.py 正式管線;輸出寫檔再讀,鐵則 5)──
export PATH="$REPO/output/stage/bin:$REPO/output/stage/lib:$PATH"
RES="$REPO/_builds/netlistbench-gen-selftest"
rm -rf "$RES"; mkdir -p "$RES"
LIM=""
[ "$LIMIT" -gt 0 ] 2>/dev/null && LIM="--limit $LIMIT"
if "$PY" "$REPO/tools/agentbench/netlistbench_selftest.py" --roots "$OUT" --results "$RES" $LIM \
    > "$RES/selftest.log" 2>&1; then rc=0; else rc=$?; fi
tail -60 "$RES/selftest.log"
exit "$rc"
