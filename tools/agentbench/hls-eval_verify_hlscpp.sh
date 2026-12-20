#!/usr/bin/env bash
# hlscpp-run verifier(實作本體)— HLS-Eval C/C++ kernel 生成題機判。
# 判準 = 上游 hls_eval/comparison.py grade_csim 的 comparison kind = "exit_code" 語義:
#   compile rc == 0 且 self-checking TB run rc == 0 → PASS;其餘 → FAIL。
#   (上游 c-sim = 純 C/C++ 編譯執行,不需要 Vitis HLS 本體 → 完全離線、完全機判。)
# env 契約(ab.py 傳入):
#   AB_TB    = private TB 絕對路徑(唯讀)
#   AB_SRCS  = private 固定依賴絕對路徑清單(標頭 / vectors.h / tb_data 資料檔)
#   AB_DUTS  = agent 交付檔清單(kernel 原始碼;.c 或 .cpp,單檔)
#   AB_LOG   = log 輸出絕對路徑;AB_TOP = top 函數名(僅記錄用)
#   AB_CXX / AB_CC(可選)= 編譯器覆寫;預設 PATH 的 c++ / cc
# 隔離:TB 以唯讀絕對路徑讀入後複製進 mktemp 沙箱 — TB 以相對路徑 #include 標頭、
#   fopen 資料檔(官方 runner 在題目目錄內跑),沙箱內平鋪同名 = 語義等義;
#   產物落沙箱,完了即刪。agent 交付檔不執行任何建置腳本,只當資料編譯。
# 判定行:log 末行 "PASS hlscpp-run …" / "FAIL: hlscpp-run …";本腳本 rc 即判定。
# 主 session 接手:建 tools/agentbench/verifiers/hlscpp-run.sh shim,
#   內容 = `exec bash "$(dirname "$0")/../hls-eval_verify_hlscpp.sh"`(ab.py 以檔名
#   verifiers/<name>.sh 找 verifier;實作置於 hls-eval_ 前綴檔,見 taskpack README)。
set -e
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-hlscpp.XXXXXX")"
trap 'rm -rf "$W"' EXIT
: "${AB_TB:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
TB_BASE="$(basename "$AB_TB")"
case "$TB_BASE" in
  *.cpp) CMP="${AB_CXX:-c++}"; STD=gnu++17 ;;
  *.c)   CMP="${AB_CC:-cc}";   STD=gnu11 ;;
  *) echo "FAIL: hlscpp-run unsupported tb extension: $TB_BASE" >> "$AB_LOG"; exit 1 ;;
esac
cp "$AB_TB" "$W/$TB_BASE"
# shellcheck disable=SC2086 — 空白分隔的絕對路徑清單(ab.py 已展開)
for f in $AB_SRCS; do cp "$f" "$W/$(basename "$f")"; done
# shellcheck disable=SC2086
for f in $AB_DUTS; do cp "$f" "$W/$(basename "$f")"; done
echo "# compile: $CMP -std=$STD -I. -O0 (top: ${AB_TOP:-?})" >> "$AB_LOG"
# shellcheck disable=SC2086
if ! ( cd "$W" && $CMP -std=$STD -I. -O0 -o "$W/hlsprog" "$TB_BASE" \
        $(for f in $AB_DUTS; do basename "$f"; done) ) >> "$AB_LOG" 2>&1; then
    echo "FAIL: hlscpp-run compile failed" >> "$AB_LOG"
    exit 1
fi
if ! ( cd "$W" && ./hlsprog ) >> "$AB_LOG" 2>&1; then
    echo "FAIL: hlscpp-run tb run rc != 0 (self-checking tb reported a mismatch)" >> "$AB_LOG"
    exit 1
fi
echo "PASS hlscpp-run: compile + tb run rc=0 (exit_code policy)" >> "$AB_LOG"
