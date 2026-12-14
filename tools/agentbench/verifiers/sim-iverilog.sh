#!/usr/bin/env bash
# sim-iverilog verifier — 編譯(唯讀 TB + agent DUT)→ vvp → grep expect。
# 參數由 ab.py 以 env 傳入:AB_TB / AB_TOP / AB_EXPECT / AB_LOG / AB_DUTS。
# 隔離:TB 以絕對路徑唯讀取用,不吃 cwd 副本;產物落在 mktemp 的沙箱,完了即刪。
set -e
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-sim.XXXXXX")"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_EXPECT:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob)
# 產物以 AB_TOP 命名(非固定 sim.vvp),讓 vvp 行程命令列帶題目特徵可供殘留/孤兒稽核
iverilog -g2012 -s "$AB_TOP" -o "$W/${AB_TOP}.vvp" "$AB_TB" $AB_DUTS > "$AB_LOG" 2>&1 \
    && vvp "$W/${AB_TOP}.vvp" >> "$AB_LOG" 2>&1 \
    && grep -qE "$AB_EXPECT" "$AB_LOG"
