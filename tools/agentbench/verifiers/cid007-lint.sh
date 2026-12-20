#!/usr/bin/env bash
# cid007-lint verifier — CVDP cid007 lint 面(官方 docker-compose 第二 service =
# pytest lint.py 的忠實轉錄;SL3-B)。參數由 ab.py 以 env 傳入:
#   AB_TB       = private/face 目錄(lint_config.vlt = 官方 verilator_config waiver,原樣)
#   AB_TOP      = HDL toplevel 名(ab.py 契約欄;本 verifier 不吃 — 官方 lint.py 也不看 top)
#   AB_DUTS     = agent 產物(空白分隔的 .sv 清單;ab.py 已展開 glob)
#   AB_SRCS     = 固定依賴源(空白分隔絕對路徑;task.yaml verifier srcs 欄 — agent 不可改)
#   AB_LOG      = log 路徑;AB_EXPECT = 成功行 regex(預設 ^PASS)
# 判準(= 官方 lint.py 的 test_lint,指令原樣):
#   verilator --lint-only -Wall -Wno-EOFNEWLINE <lint_config.vlt> <sources>;rc == 0 才過
#   (-Wall 下 warning 即 rc≠0:「Exiting due to N warning(s)」)。
# 佈局:檔案複製到 <沙箱>/code/rtl/<原檔名>,命令列給絕對路徑 — 官方 waiver 的
#   `-file "*/code/rtl/<檔>"` 是路徑比對(verilator 的 * 可跨 /;2026-12-14 實測:佈局
#   不同 = 題目的逐檔 waiver 失效)。參數序 = 固定依賴(AB_SRCS)先、agent 產物後
#   (= cocotb2 verifier 的 sources=src+dut 同序);同檔名 = 依賴勝(固定檔不可改)。
# 已記差異:verilator 版本(官方映像不可考 vs 本工具鏈)— -Wall 的規則集與 waiver 的
#   -match 措辭隨版本變。DECLFILENAME 在 -Wall 內:harness 的交付檔名對 lint 題不適用
#   「檔名不拘」(產生器已在題目 spec.md 載明:檔名須與 module 名一致)。
# log 行的 class 語意(ab.py _classify_metric):
#   `PASS cid007-lint`                          → pass
#   `FAIL: cid007-lint verilator rc=<n> …`      → tb-fail(agent 解 lint 不乾淨;
#                                                 前 12 則 %Error / %Warning 診斷行內縮兩格)
#   `HARNESS cid007-lint <reason>`              → harness-error(缺 vlt / 找不到 verilator)
# 執行契約:由 ab.py 在 stage 環境下呼叫(PATH 含 stage bin;verilator 另以 REPO 相對的
#   output/stage/bin 優先)。verilator 輸出先寫檔再判 rc(不靠管道早退);產物落 mktemp
#   沙箱,完了即刪。
set -e
REPO="$(cd "$(dirname "$0")/../../.." && pwd)"
STAGE_BIN="$REPO/output/stage/bin"
VERILATOR="verilator"
if [ -x "$STAGE_BIN/verilator" ]; then VERILATOR="$STAGE_BIN/verilator"; fi
# 沙箱只在結束時清(判決段先把結果寫進 AB_LOG);路徑取正規化實體路徑
# (TMPDIR 帶尾斜線時 mktemp 會生出 `//`,與 verilator 輸出的路徑字串對不起來)
W="$(mktemp -d "${TMPDIR:-/tmp}/ab-cid007-lint.XXXXXX")"
trap 'rm -rf "$W"' EXIT
W="$(cd "$W" && pwd -P)"
: "${AB_TB:?}" "${AB_TOP:?}" "${AB_LOG:?}" "${AB_DUTS:?}"
[ -f "$AB_TB/lint_config.vlt" ] || {
    echo "HARNESS cid007-lint private/face 缺 lint_config.vlt" >> "$AB_LOG"; exit 1; }
if ! command -v "$VERILATOR" >/dev/null 2>&1; then
    echo "HARNESS cid007-lint 找不到 verilator($VERILATOR)" >> "$AB_LOG"; exit 1
fi
mkdir -p "$W/code/rtl" "$W/rundir"

# ── 佈局:固定依賴先、agent 產物後;原檔名複製進 code/rtl/,命令列去重 ──────────────
args=""
seen=" "
add() {   # shellcheck disable=SC2086 — 呼叫端刻意對空白分隔清單作 word splitting
    local f b
    for f in "$@"; do
        b="$(basename "$f")"
        case "$seen" in *" $b "*) continue ;; esac
        seen="$seen$b "
        cp "$f" "$W/code/rtl/$b"
        args="$args $W/code/rtl/$b"
    done
}
add ${AB_SRCS:-}
add $AB_DUTS

# ── 官方指令原樣(cwd = rundir,同官方 working_dir);輸出寫檔再判 rc ────────────────
# shellcheck disable=SC2086 — args 是空白分隔的絕對路徑清單
rc=0
( cd "$W/rundir" && "$VERILATOR" --lint-only -Wall -Wno-EOFNEWLINE \
        "$AB_TB/lint_config.vlt" $args ) > "$W/lint_results.log" 2>&1 || rc=$?
if [ "$rc" -ne 0 ]; then
    # 診斷行內縮兩格(不改變 ab.py 的 class 判讀);沙箱路徑剝掉以便閱讀
    # (errors 含 verilator 的末行 `%Error: Exiting due to …`)
    ne="$(grep -c '^%Error' "$W/lint_results.log" || true)"
    nw="$(grep -c '^%Warning' "$W/lint_results.log" || true)"
    echo "FAIL: cid007-lint verilator rc=$rc errors=$ne warnings=$nw" >> "$AB_LOG"
    awk -v pfx="$W/code/rtl/" '/^%(Error|Warning)/ {
            if (n++ < 12) { s = $0; i = index(s, pfx)
                if (i) s = substr(s, 1, i - 1) substr(s, i + length(pfx))
                print "  | " substr(s, 1, 200) } }' "$W/lint_results.log" >> "$AB_LOG"
    exit 1
fi
echo "PASS cid007-lint" >> "$AB_LOG"
grep -qE "${AB_EXPECT:-^PASS}" "$AB_LOG"
