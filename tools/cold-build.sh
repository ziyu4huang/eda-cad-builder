#!/usr/bin/env bash
# tools/cold-build.sh — 冷建置量測(構面 ①;docs/baseline-metrics.md §1 的「冷建」口徑)
#
#   tools/cold-build.sh            # 清 60 個組件建置目錄 + _libs + output/stage → tools/build.sh,印 COLD_WALL_SECS
#   tools/cold-build.sh --dry-run  # 只列出會清掉什麼
#
# 與舊食譜 `rm -rf _builds _libs output/stage` 的差異:_builds/ 現在還住著 ledger、長跑 log、
# dispatch 工作樹(2026-12-21 長跑協定),整個 rm -rf 會把帳一起刪掉 — 所以只清每組件的
# `_builds/<name>`(components.tsv 列序)。skip marker(stage 內)隨 output/stage 一起消失 = 真冷建。
# 判準全測不開 ccache / FORCE( FORCE 對冷建無意義:沒有 marker 可跳)。
set -euo pipefail
cd "$(dirname "$0")/.." || exit 2
source builder/common.sh
names=$(awk -F'\t' '!/^#/ && NF >= 1 && $1 != "" {print $1}' builder/components.tsv)
if [ "${1:-}" = "--dry-run" ]; then
    for c in $names; do echo "_builds/$c"; done; echo "_libs"; echo "output/stage"; exit 0
fi
[ -x "$STAGE_ROOT/bin/yosys" ] || { echo "cold-build: 目前沒有 stage(本來就是冷)— 照建" >&2; }
for c in $names; do rm -rf "${BUILDS_ROOT:?}/$c"; done
rm -rf "${LIBS_ROOT:?}" "${STAGE_ROOT:?}"
t0=$SECONDS
ALLOW_COLD=1 tools/build.sh
echo "COLD_WALL_SECS=$((SECONDS - t0))  組件 $(echo "$names" | wc -l | tr -d ' ')  marker 檔 $(ls "$STAGE_ROOT/share/eda/components.d" | wc -l | tr -d ' ')"
