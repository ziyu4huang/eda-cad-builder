#!/usr/bin/env bash
# tools/eda-run.sh — 長跑(>10 分)唯一合法啟動器:tmux + 單一 log 檔 + EXIT= 標記 + ledger
#
#   tools/eda-run.sh <what> <cmd...>
#   例:tools/eda-run.sh linux-cold env BUILD_START=slang BUILD_NPROC=9 LINUX_SRC_REF=WORKTREE tools/baseline.sh linux
#
#   * session = eda-<what>;已存在 → 拒絕(exit 2;負控:有工作在跑時不得再開 — 鐵則「動 volume 前先查現況」)
#   * log = _builds/<what>-<ts>.log(每次新檔;append 舊 log 的 EXIT= 行會讓 watcher 假綠)
#   * ledger = _builds/ledger.tsv(ts / what / START|FINISH / rc / HEAD / log);tools/eda-resume.sh 據此判定
#   * 指令以 %q 寫成 .cmd 檔交給 bash,不在 tmux 字串裡巢狀引號(2026-12-20 兩次引號炸的教訓)
#   * log 路徑只展開一次(2026-12-20 兩個 $(date) 分別展開 → log 與 EXIT 行可能落進不同檔)
set -euo pipefail
what="${1:-}"
[ -n "$what" ] && [ $# -ge 2 ] || { sed -n '2,10p' "$0"; exit 2; }
shift
case "$what" in *[!A-Za-z0-9._-]*) echo "ERROR: <what> 只能含 [A-Za-z0-9._-]" >&2; exit 2 ;; esac
repo="$(git rev-parse --show-toplevel)"; cd "$repo"; mkdir -p _builds
session="eda-$what"
if tmux has-session -t "=$session" 2>/dev/null; then
    echo "REFUSED:tmux session $session 已在執行 — 先跑 tools/eda-resume.sh" >&2; exit 2
fi
# 鐵則 1 落地為工具(2026-12-24 教訓:eda-resume 檢查與啟動寫在同一條命令、沒看 exit 3 就開跑,
# 與別的 session 重疊):有任何 eda-* session 在跑就拒絕;並行只在 EDA_RUN_ALLOW_CONCURRENT=1 時放行。
if [ "${EDA_RUN_ALLOW_CONCURRENT:-0}" != "1" ]; then
    tools/eda-resume.sh > /dev/null 2>&1
    case $? in
        3) echo "REFUSED:有其他 eda-* session 在跑(tools/eda-resume.sh exit 3)— 等它結束;並行須 EDA_RUN_ALLOW_CONCURRENT=1" >&2; exit 3 ;;
    esac
fi
ts="$(date +%Y%m%d-%H%M%S)"
log="$repo/_builds/$what-$ts.log"; cmdf="$repo/_builds/$what-$ts.cmd"; ledger="$repo/_builds/ledger.tsv"
head_sha="$(git rev-parse --short HEAD)"
printf "%q " "$@" > "$cmdf"; echo >> "$cmdf"
printf '%s\t%s\t%s\t%s\t%s\t%s\n' "$ts" "$what" START - "$head_sha" "$log" >> "$ledger"
tmux new-session -d -s "$session" \
    "cd $(printf "%q" "$repo") && { EDA_RUN=1 bash $(printf "%q" "$cmdf") > $(printf "%q" "$log") 2>&1; rc=\$?; echo EXIT=\$rc >> $(printf "%q" "$log"); printf '%s\t%s\t%s\t%s\t%s\t%s\n' \"\$(date +%Y%m%d-%H%M%S)\" $what FINISH \$rc $head_sha $(printf "%q" "$log") >> $(printf "%q" "$ledger"); }"
# 啟動已完成;以下只是資訊行。消費端早退(`eda-run.sh … | head -2`)不得 SIGPIPE 殺掉啟動器 —
# 2026-12-22 自踩:tmux 已起、ledger 已寫,啟動器卻以 rc=141 收場看起來像失敗(鐵則 5 的變種;
# 負控 = `tools/eda-run.sh x true | head -0` → 修前 rc=141、修後 rc=0 且 ledger 有 START/FINISH)。
trap '' PIPE
echo "launched: session=$session" || true
echo "  log:    $log" || true
echo "  status: tools/eda-resume.sh  |  tail -n 5 $log" || true