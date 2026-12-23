#!/usr/bin/env bash
# tools/agentbench/sdl5-dispatch-log.sh <task> [attempt] — 派工那一刻記帳(主 session 派子代理「之前」跑)
#
#   做兩件事:waves.tsv 加一列(波次 / 派工時間 / 題),帳本加一列 <task> <attempt> redispatch(非終端列)。
#   redispatch 列的用意:sdl5-status 的「在飛」判定看「該題該次的最後一列」是否終端 — 重派一個有舊
#   transport-fail / ratelimit 列的題時,若只看「有沒有終端列」,它會永遠不出現在在飛清單(2026-12-23 實踩)。
#   WAVE=w12 可指定波次;沒給就沿用 waves.tsv 最後一列的波次。
cd "$(dirname "$0")/../.." || exit 2
T="${1:?task}"; A="${2:-a1}"; LED=_builds/sdl5/ledger.tsv; WAVES=_builds/sdl5/waves.tsv
grep -qx "$T" _builds/sdl5/tasks.txt || { echo "dispatch-log: $T 不在 tasks.txt" >&2; exit 2; }
last=$(tail -n 1 "$WAVES" 2>/dev/null | cut -f1); W="${WAVE:-$last}"; [ -n "$W" ] || { echo "dispatch-log: waves.tsv 無波次可沿用,請給 WAVE=" >&2; exit 2; }
now=$(date '+%m-%d %H:%M')
printf '%s\t%s\t%s\n' "$W" "$now" "$T" >> "$WAVES"
[ -n "$(tail -c 1 "$LED" 2>/dev/null)" ] && printf '\n' >> "$LED"
printf '%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\t%s\n' "$T" "$A" "redispatch" "-" "-" "-" "-" "-" "dispatched $(date +%H:%M) (wave $W)" >> "$LED"
echo "dispatch-log: $W $now $T/$A"
