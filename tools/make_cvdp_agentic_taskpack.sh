#!/usr/bin/env bash
# make_cvdp_agentic_taskpack.sh — CVDP v1.1.0 agentic / agentic-heavy 兩分集 → committed taskpack。
# 鐵則 3 慣例(同 make_cvdp_taskpack.sh):來源快取 vendor/src/cvdp-fixture/(audit 對 *-fixture
# 免 MANIFEST),離線端零觸網;成品(tools/agentbench/taskpack/cvdp_agentic/)commit 進 repo。
# 與既有的 tools/make_cvdp_taskpack.sh(nonagentic 分集 → taskpack/cvdp/)互不相依:獨立 bench、
# 獨立 verifier(cvdp-agentic)、獨立轉錄核心(tools/agentbench/cvdp_agentic_transcribe.py)。
# 用法:
#   tools/make_cvdp_agentic_taskpack.sh            # 轉錄(S0 單元自檢恆開)
#   tools/make_cvdp_agentic_taskpack.sh --check    # 重算 + 逐位元組對照(換 cwd 再跑一次)
#   tools/make_cvdp_agentic_taskpack.sh --negctl   # 初步驗證(負控):空交付 + 起始檔複製 兩種交付走
#     [--results DIR --emit-budget FILE …]        # ab.py verify 正式路徑(需 verifier shim 已安裝;
#     # 參數轉給 tools/agentbench/cvdp_agentic_negctl.py)
# 快取內容(pin = tools/agentbench/cvdp_agentic_pins.json;抓取日 2026-12-20):
#   cvdp_v1.1.0_agentic_code_generation_no_commercial.jsonl                    92 題
#   cvdp_v1.1.0_agentic_heavy_code_generation_no_commercial.jsonl              75 題
#   (external submodule vendor/external/bench-cvdp-heavy/)
#   cvdp_v1.1.0_agentic_heavy_code_generation_public/<repo>.bundle × 35(合計 296.9 MB)
#     — heavy 的 context git bundle;repo = eda-cad-builder-bench-cvdp-heavy,HF 上共 40 個,
#     只收 no_commercial heavy 題引用且 bytes <= 200 MB 者;展開到 _builds/cvdp-agentic-heavy/
#     (gitignored),不進 core repo。離線機:git submodule update --init vendor/external/bench-cvdp-heavy。
#     超過上限的 1 個 repo(SoomRV 1034 MB)= 1 題記 bundle_size 不收。
# 授權:dataset 非代碼 CC BY 4.0、代碼(TB / harness)Apache-2.0 — 每題 NOTICE.md 帶歸屬
# (LICENSE / NOTICE 快取在同目錄)。上游未釋出參考解(patch 欄值全空)→ 無正控;本輪驗證目標 =
# 官方 harness 在離線工具鏈可跑 + 起始狀態 / 空交付必 FAIL(見 --negctl 與 pack 的 REJECTS.md)。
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
  --negctl) mode=negctl ;;
  *) echo "用法:$0 [--check|--negctl]"; exit 2 ;;
esac

FIX="vendor/src/cvdp-fixture"
PACK="tools/agentbench/taskpack/cvdp_agentic"
[ -f "$FIX/PIN-agentic.txt" ] || { echo "缺來源快取 $FIX/PIN-agentic.txt"; exit 2; }

case "$mode" in
  transcribe)
    "$PY" tools/agentbench/cvdp_agentic_transcribe.py --fixture "$FIX" --out "$PACK"
    ;;
  check)
    "$PY" tools/agentbench/cvdp_agentic_transcribe.py --fixture "$FIX" --out "$PACK" --check
    # 換一個 cwd 再跑一次(--check 的 cwd 無關性)
    (cd "$REPO/tools" && "$PY" agentbench/cvdp_agentic_transcribe.py \
        --fixture "../$FIX" --out "../$PACK" --check)
    ;;
  negctl)
    # 初步驗證(負控):其餘參數轉給 cvdp_agentic_negctl.py
    #   --results DIR / --modes starter,empty,svcN / --only PREFIX / --jobs N / --emit-budget FILE
    shift
    "$PY" tools/agentbench/cvdp_agentic_negctl.py --pack "$PACK" "$@"
    ;;
esac
