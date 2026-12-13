#!/usr/bin/env bash
# sim-iverilog verifier — 編譯(唯讀 TB + agent DUT)→ vvp → grep expect。
# 參數由 ab.py 以 env 傳入:AB_TB / AB_TOP / AB_EXPECT / AB_LOG / AB_DUTS。
# 隔離:TB 以絕對路徑唯讀取用,不吃 cwd 副本;產物落在 mktemp 的沙箱,完了即刪。
set -e
W="$(mktemp -d)"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_EXPECT:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob)
iverilog -g2012 -s "$AB_TOP" -o "$W/sim.vvp" "$AB_TB" $AB_DUTS > "$AB_LOG" 2>&1 \
    && vvp "$W/sim.vvp" >> "$AB_LOG" 2>&1 \
    && grep -qE "$AB_EXPECT" "$AB_LOG"
