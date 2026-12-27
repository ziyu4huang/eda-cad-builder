#!/usr/bin/env bash
# tools/agentbench/sdl5-triage.sh — SDL8 死亡自動分診的入口(邏輯 / 契約全在 sdl5-triage.py 檔頭)
#
#   tools/agentbench/sdl5-triage.sh [--hours 30] [--limit 80] [--apply] [--no-collect] [--task <t>] [--report <json>]
#   tools/agentbench/sdl5-triage.sh --selftest        # 暫存 DSH_HOME + 暫存帳本的正控 / 負控(無 zstd → SKIP)
#
# 子 session 結局 → 分類(max-tokens:reasoning-spiral / text-loop / output-cap / context-overflow;quota-429;transport;
# stalled)→ 對回 _builds/sdl5/<task>/<attempt>(第一則 user/message 的工作目錄)→ 帳本列(sdl5-ledger-row.sh)→
# 收案(ALLOW_UNFIN=1)→ 分級 / 路由建議。預設唯讀;--apply 才寫。
# rc:0 = 完成;1 = 唯讀發現待寫的死亡 / 停滯列(未 --apply),或 --apply 時有腳本失敗;2 = 環境壞掉(缺 zstd / 帳本)
set -uo pipefail
cd "$(dirname "$0")/../.." || exit 2
source builder/common.sh
set +e
export PATH="$STAGE_ROOT/bin:$PATH"
PY="$STAGE_ROOT/bin/python3"
[ -x "$PY" ] || { echo "sdl5-triage: 缺 stage python(${PY})— 先跑 tools/build.sh" >&2; exit 2; }
exec "$PY" tools/agentbench/sdl5-triage.py "$@"
