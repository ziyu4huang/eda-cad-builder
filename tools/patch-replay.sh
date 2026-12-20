#!/usr/bin/env bash
# tools/patch-replay.sh — patch 系列可重放驗證(升級上游的先決檢查;audit-offline.sh
# 以 --check-all 整合,慣例見 patches/README.md)
#
# 對 patches/<comp>/NNNN-*.patch 依檔名字典序在 vendor/src/<comp>(slim 基準樹,
# 見 vendor.sh)上乾跑(patch --dry-run)。任何一條失配 = patch 系列與 pin 基準脫鉤
# (上游換版未 rebase、或 patch 指錯目標)→ 紅燈,不准升級。
# 用法:
#   tools/patch-replay.sh --check-all   # 全部組件(無參數同義;供 audit 呼叫)
#   tools/patch-replay.sh <comp>        # 單組件
# sparse 樹未 checkout 的來源記 SKIP(與 audit 的 vendor 完整性段同條件)。
set -e
cd "$(dirname "$0")/.."

sparse_mode=0
[ "$(git config --bool core.sparseCheckout 2>/dev/null || echo false)" = "true" ] && sparse_mode=1
fails=0; checked=0

run_comp() {
    local comp="$1" d="vendor/src/$1" p
    if [ ! -d "$d" ]; then
        if [ "$sparse_mode" -eq 1 ]; then
            echo "SKIP: $comp(sparse 樹未 checkout)"
            return 0
        fi
        echo "FAIL: vendor/src/$comp 缺失(patch 基準樹不存在)"
        return 1
    fi
    for p in "patches/$comp"/*.patch; do
        [ -f "$p" ] || continue
        # 標頭必須是 a/ b/ 相對形式(diff -u dir1 dir2 會把絕對路徑與本機帳號寫進標頭:
        # 外洩本機資訊,且可套用與否取決於工具對 --- / +++ 的取捨)
        # (新增檔的合法標頭 --- /dev/null、刪除檔的合法標頭 +++ /dev/null 都不算;
        #  2026-12-20 首版漏了 --- 的豁免、次版漏了 +++ 的豁免,各誤判一次)
        if grep -E '^(---|\+\+\+) ' "$p" | grep -vE '^(---|\+\+\+) /dev/null$' \
                | grep -qE '^(---|\+\+\+) /|/Users/'; then
            echo "FAIL: $p — 標頭含絕對路徑(改寫成 --- a/<路徑> / +++ b/<路徑>;見 patches/README.md 標頭格式)"
            return 1
        fi
        if patch --dry-run -d "$d" -p1 < "$p" >/dev/null 2>&1; then
            echo "PASS: $p"
        else
            echo "FAIL: $p — 在 vendor/src/$comp 無法乾淨套用(pin 漂移或 patch 過時;升級前先 rebase,見 patches/README.md)"
            return 1
        fi
    done
}

if [ "${1:-}" = "--check-all" ] || [ -z "${1:-}" ]; then
    for d in patches/*/; do
        [ -d "$d" ] || continue
        ls "$d"/*.patch >/dev/null 2>&1 || continue
        checked=$((checked+1))
        run_comp "$(basename "$d")" || fails=1
    done
    if [ "$checked" -eq 0 ]; then
        echo "SKIP: 無 patch 系列"
    else
        [ "$fails" -eq 0 ] && echo "PASS: patch 重放($checked 個組件系列全部可在基準樹乾淨套用)"
    fi
    exit $fails
fi

run_comp "$1"
