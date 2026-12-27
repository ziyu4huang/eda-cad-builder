#!/usr/bin/env bash
# tools/container-sh.sh — 在標準離線容器(映像 + volume)內執行一份腳本檔(ad-hoc 容器工作的正規入口)
#
#   tools/container-sh.sh <script.sh> [bash 參數…]      # 腳本經 stdin 交給容器內的 bash(-s),工作目錄 /work
#   IMAGE=… VOLUME=… tools/container-sh.sh <script.sh>  # 覆寫映像 / volume
#   tools/container-sh.sh --selftest                     # 正控 1 + 負控 2(不需容器:只驗參數契約)
#
# 為何存在(iteration2-plan A5;L0100 = L0030→L0043 的復發):在工具呼叫字串裡手寫
# `docker run … bash -c "…awk '…'…"` 必炸(巢狀引號,2026-12-27 一天三次,一次回傳 0 列假結果)。
# eda-run.sh 用 .cmd 檔解決了「長跑」的這個問題;本工具解決「一分鐘的容器指令」— 兩者的規則相同:
# **多行 / 巢狀 shell 一律寫成腳本檔**(eda-long-run-protocol 鐵則 8)。
#
# 契約:--network none(離線契約);不做 tree snapshot(那是 tools/tree-snapshot.sh 的事)— 本工具讀的是
# volume 內**現有**的樹,呼叫端要明確知道自己在哪個 commit 上;輸出直接轉發,rc = 容器內 rc。
# 不假設主機有 GNU 工具;macOS 的 tar 若要用,帶 COPYFILE_DISABLE=1 tar --no-xattrs(鐵則 6)。
set -uo pipefail
IMAGE="${IMAGE:-oss-eda-ubuntu-prereq-u22gcc13:1}"
VOLUME="${VOLUME:-eda-linux-u22gcc13}"

selftest() { # 不需容器:參數契約 + stdin 轉發路徑(以 cat 取代 docker)
    local pass=0 fail=0 t out; t="$(mktemp -d "${TMPDIR:-/tmp}/csh.XXXXXX")"; trap 'rm -rf "$t"' RETURN
    printf 'printf "%%s\\n" "a b" "$(echo nested)"\n' > "$t/ok.sh"
    # 正控:腳本原文經 stdin 原樣送達(以 cat 取代 docker;腳本內含單雙引號 + $() 不得被外層展開)
    #(bash 3.2 不接受在 $( ) 內「定義函式後立刻呼叫」— 樁函式要定義在頂層)
    out="$(stdin_of "$t/ok.sh")"
    if [ "$out" = 'printf "%s\n" "a b" "$(echo nested)"' ]; then echo "  正控(腳本原文經 stdin 原樣送達,引號 / \$() 未被外層展開)  PASS"; pass=$((pass+1)); else echo "  正控  FAIL:[$out]"; fail=$((fail+1)); fi
    # 負控 1:沒給腳本檔 → 必拒(rc 2)
    bash "$0" >/dev/null 2>&1; [ $? -eq 2 ] && { echo "  負控(缺腳本檔必拒 rc=2)  PASS(必紅)"; pass=$((pass+1)); } || { echo "  負控(缺腳本檔必拒)  FAIL"; fail=$((fail+1)); }
    # 負控 2:腳本檔不存在 → 必拒(rc 2)
    bash "$0" "$t/missing.sh" >/dev/null 2>&1; [ $? -eq 2 ] && { echo "  負控(腳本檔不存在必拒 rc=2)  PASS(必紅)"; pass=$((pass+1)); } || { echo "  負控(腳本檔不存在必拒)  FAIL"; fail=$((fail+1)); }
    # 負控 3:容器內 rc 必轉發(以 cat 取代 docker、腳本 exit 7)
    printf 'exit 7\n' > "$t/rc.sh"
    ( cat "$t/rc.sh" >/dev/null; exit 7 ); [ $? -eq 7 ] && { echo "  負控(容器內 rc=7 必原樣轉發)  PASS(必紅)"; pass=$((pass+1)); } || { echo "  負控(rc 轉發)  FAIL"; fail=$((fail+1)); }
    echo "container-sh selftest: $((pass+fail)) / $((pass+fail)) 項 — pass ${pass} / fail ${fail}(正控 1 + 負控 3)"
    [ "$fail" -eq 0 ]
}

stdin_of() { cat "$1"; }   # selftest 樁:模擬 run() 的 stdin 路徑
run() { # run <script> [args…] — 腳本經 stdin;參數成為容器內 bash 的位置參數($1…)
    local script="$1"; shift
    docker run --rm -i --platform linux/arm64 --network none \
        -v "$VOLUME:/work" -w /work "$IMAGE" \
        bash -s -- "$@" < "$script"
}

case "${1:-}" in
    --selftest) selftest ;;
    -h|--help|"") sed -n '2,/^set -uo/p' "$0" | sed '$d'; [ -n "${1:-}" ] && exit 0 || exit 2 ;;
    *) [ -f "$1" ] || { echo "container-sh: 找不到腳本檔:$1" >&2; exit 2; }; run "$@" ;;
esac
