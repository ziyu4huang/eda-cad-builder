#!/usr/bin/env bash
# sim-iverilog verifier — 編譯(唯讀 TB + agent DUT)→ vvp → grep expect。
# 參數由 ab.py 以 env 傳入:AB_TB / AB_TOP / AB_EXPECT / AB_LOG / AB_DUTS;
#   AB_SRCS(可選,task.yaml srcs)= 編譯在 TB 之前的固定前導源檔 — 例 RTLLM 的官方
#   `vcs -timescale=1ns/1ns` 以一個只有 `timescale 指令的小檔等義(iverilog 無對應旗標)。
# 隔離:TB 以絕對路徑唯讀取用,不吃 cwd 副本;產物落在 mktemp 的沙箱,完了即刪。
set -e
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-sim.XXXXXX")"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_EXPECT:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
AB_EXPECT_NORM="$(printf '%s' "$AB_EXPECT" | sed -E 's/\\d/[0-9]/g; s/\\D/[^0-9]/g; s/\\w/[A-Za-z0-9_]/g; s/\\W/[^A-Za-z0-9_]/g')"
# shellcheck disable=SC2086 — DUTS 是空白分隔的檔案清單(ab.py 已展開 glob)
# 產物以 AB_TOP 命名(非固定 sim.vvp),讓 vvp 行程命令列帶題目特徵可供殘留/孤兒稽核
# shellcheck disable=SC2086 — AB_SRCS 同為空白分隔的絕對路徑清單(多數題為空)
iverilog -g2012 -s "$AB_TOP" -o "$W/${AB_TOP}.vvp" $AB_SRCS "$AB_TB" $AB_DUTS > "$AB_LOG" 2>&1 \
    && vvp "$W/${AB_TOP}.vvp" >> "$AB_LOG" 2>&1 \
    && grep -qE "$AB_EXPECT_NORM" "$AB_LOG"
# 防禦:expect 一律正規化成 POSIX ERE(\d → [0-9];BSD grep 的延伸 GNU grep -E 不認 — 2026-12-21
# Linux 全測 VerilogEval 310 題 good 解全 FAIL,模擬其實 Mismatches: 0)。新增 expect 由 taskpack-lint E8 把關。

