#!/usr/bin/env bash
# tools/eda-resume.sh — resume / 開工前的第一步(唯讀):ledger → tmux → docker → log 的 EXIT 行
#
#   exit 3 = 有 eda-* session 在跑:禁止再啟動、禁止動 volume(用 eda_runs_status / tail 等它)
#   exit 0 = 閒置:可以 tools/eda-run.sh 啟動
#
# 2026-12-21 教訓:冷建置 22:40 EXIT=1,放了 21 小時沒人發現;隔天「resume」沒讀 log、
# 差點在已有 15G 部分建置樹的 volume 上再開一次。狀態要活在檔案(ledger + EXIT 行),不活在對話 context。
set -uo pipefail
cd "$(dirname "$0")/.."
ledger="_builds/ledger.tsv"
echo "== tmux eda-* =="
sessions="$(tmux ls 2>/dev/null | grep -o '^eda-[A-Za-z0-9._-]*' || true)"
[ -n "$sessions" ] || echo "(none)"
echo "== docker =="
dp="$(docker ps --format '{{.Names}} | {{.Image}} | {{.Status}}' 2>/dev/null | head -n 5)"
[ -n "$dp" ] && echo "$dp" || echo "(no containers)"
running=0; running_what=" "
for s in $sessions; do
    running=1; running_what="$running_what${s#eda-} "
    log="$(ls -t _builds/"${s#eda-}"-*.log 2>/dev/null | head -1)"
    echo "RUNNING  $s  log=${log:-?}"
    [ -n "$log" ] && tail -n 3 "$log" | sed 's/^/    /'
done
echo "== ledger 最近 6 行 =="
[ -f "$ledger" ] && tail -n 6 "$ledger" || echo "(no ledger — 舊式執行;改用 tools/eda-run.sh)"
# ledger 有 START 無 FINISH → 看 log 的 EXIT 行判定已結束 / 中斷
if [ -f "$ledger" ]; then
    while IFS= read -r row; do
        what="$(printf '%s\n' "$row" | cut -f2)"; log="$(printf '%s\n' "$row" | cut -f6)"
        case "$running_what" in *" $what "*) continue ;; esac   # 還在跑的不算未完
        grep -q "$(printf '\t%s\tFINISH\t' "$what")" "$ledger" && continue
        ex="$(grep '^EXIT=' "$log" 2>/dev/null | tail -1)"
        if [ -n "$ex" ]; then echo "ENDED    $what  $ex(FINISH 未記 — tmux session 在寫 ledger 前被殺)";
        else echo "INTERRUPTED $what  log 無 EXIT 行 → 續建請帶 BUILD_START=<最後完成組件>"; fi
    done < <(grep "$(printf '\tSTART\t')" "$ledger")
fi
echo "== 近 2 天無 EXIT 行的 log(舊式執行)=="
find _builds -maxdepth 1 -name '*.log' -mtime -2 -print0 2>/dev/null | while IFS= read -r -d '' f; do
    grep -q '^EXIT=' "$f" || echo "  NO-EXIT: $f"
done
if [ "$running" -eq 1 ]; then
    echo "VERDICT: RUNNING — 不要重啟;用 eda_runs_status 追蹤"; exit 3
fi
echo "VERDICT: idle — 可啟動(tools/eda-run.sh <what> <cmd...>)"; exit 0