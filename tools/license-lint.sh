#!/usr/bin/env bash
# tools/license-lint.sh — 授權契約:每個 vendored 來源都有一列人工確認過的授權(R1,
# docs/repo-family-plan.md Step 2),repo 根有 Apache-2.0 的 LICENSE。
#
#   tools/license-lint.sh               # 檢查(audit 呼叫;rc 0 = 過)
#   tools/license-lint.sh --selftest    # 正控 1 + 負控 5(每個壞形先斷言存在,再斷言必紅)
#   tools/license-lint.sh --root <dir>  # 對另一份樹檢查(selftest 用)
#
# 契約:
#   L1 雙向:vendor/MANIFEST.txt 每個 name 在 vendor/LICENSES.tsv 恰有一列;反之每列都對應一個 name
#   L2 spdx 欄非空(多授權用 " OR " / 例外用 " WITH ",SPDX Expression 風格)
#   L3 evidence:不是 "upstream" 時,該檔必存在於 vendor/src/<name>/ 下(sparse 樹未 checkout → SKIP);
#      填 "upstream"(tree 無授權檔)必須附 note
#   L4 repo 根 LICENSE = Apache-2.0 本文(Own code;第三方授權在 vendor/LICENSES.tsv 與各來源樹內)
# 純 bash 3.2 + awk(容器無 python 也能跑)。本檔不得觸網(鐵 1)。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

usage() { sed -n '2,/^set -uo/p' "$0" | sed '$d'; }
check() { # check <root>  → 把結果印到 stdout,rc 0/1
    local root="$1" fails=0 n_rows n_src skip=0
    local man="$root/vendor/MANIFEST.txt" lic="$root/vendor/LICENSES.tsv"
    if [ ! -f "$man" ]; then echo "FAIL: 缺 $man"; return 1; fi
    if [ ! -f "$lic" ]; then echo "FAIL: 缺 ${lic}(vendor/LICENSES.tsv)"; return 1; fi
    # 注意:bash 3.2 在 C locale 會把緊接變數名後的多位元組字元(、( 等)吃進變數名 → 一律加 {}
    n_rows=$(awk 'NR>1 && NF' "$lic" | wc -l | tr -d ' ')
    n_src=$(awk 'NF' "$man" | wc -l | tr -d ' ')
    [ "$(head -1 "$lic")" = $'name\tspdx\tevidence\tnote' ] || { echo "FAIL: LICENSES.tsv 表頭必為 name/spdx/evidence/note"; fails=1; }
    # L1 + L2 + L3(逐列)
    while IFS=$'\t' read -r name spdx ev note; do
        [ -z "${name:-}" ] && continue
        case "$name" in name) continue ;; esac
        n=$(awk -v n="$name" '{print $1}' "$man" | grep -cx -- "$name" || true)
        if [ "$n" -eq 0 ]; then echo "FAIL: L1 LICENSES.tsv 列 $name 不在 MANIFEST.txt"; fails=1; continue; fi
        if [ -z "${spdx:-}" ]; then echo "FAIL: L2 $name 的 spdx 欄為空"; fails=1; fi
        if [ "${spdx:-}" != "${spdx//	/}" ] || [ "$(echo "$spdx" | awk '{print NF}')" -gt 6 ]; then
            echo "FAIL: L2 $name 的 spdx 欄不是單一 SPDX 風格運算式:$spdx"; fails=1
        fi
        if [ "${ev:-}" = upstream ]; then
            [ -z "${note:-}" ] && { echo "FAIL: L3 $name evidence=upstream 必須附 note(為何 tree 內無授權檔)"; fails=1; }
        elif [ -z "${ev:-}" ] || [[ "$ev" == /* ]] || [[ "$ev" == *..* ]]; then
            echo "FAIL: L3 $name 的 evidence 欄為空或非相對路徑:$ev"; fails=1
        elif [ ! -d "$root/vendor/src/$name" ]; then
            skip=$((skip+1))
        elif [ ! -f "$root/vendor/src/$name/$ev" ]; then
            echo "FAIL: L3 $name 的 evidence 檔不存在:vendor/src/$name/$ev"; fails=1
        fi
    done < "$lic"
    # L1 反向:MANIFEST 每個 name 都要有一列
    while read -r name _; do
        case "${name:-}" in ''|\#*) continue ;; esac
        n=$(awk -F'\t' -v n="$name" 'NR>1 && $1==n' "$lic" | wc -l | tr -d ' ')
        if [ "$n" -ne 1 ]; then echo "FAIL: L1 MANIFEST 來源 $name 在 LICENSES.tsv 有 $n 列(必為 1)"; fails=1; fi
    done < "$man"
    # L4
    if [ ! -f "$root/LICENSE" ]; then echo "FAIL: L4 repo 根缺 LICENSE"; fails=1
    elif ! grep -q '^ *Apache License' "$root/LICENSE" || ! grep -q 'Version 2.0, January 2004' "$root/LICENSE" \
         || ! grep -q 'WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND' "$root/LICENSE"; then
        echo "FAIL: L4 LICENSE 不是 Apache-2.0 本文(自有程式碼的授權)"; fails=1
    fi
    if [ "$fails" -eq 0 ]; then
        local skipmsg=""
        [ "$skip" -gt 0 ] && skipmsg="(${skip} 個來源未 checkout → SKIP)"
        echo "PASS: 授權契約(L1 雙向 ${n_src}/${n_rows}、L2 spdx、L3 evidence${skipmsg}、L4 LICENSE Apache-2.0)"
        return 0
    fi
    return 1
}

selftest() { # 正控 1 + 負控 5;每個負控先斷言「壞形存在」再斷言「必紅」(沒有壞形就通過 = 假綠)
    local t pass=0 fail=0 i bad
    t="$(mktemp -d "${TMPDIR:-/tmp}/liclint.XXXXXX")"; trap 'rm -rf "$t"' RETURN
    # 最小樹:MANIFEST 2 個來源、LICENSES 2 列、LICENSE 本文(取 repo 根的)
    mkdir -p "$t/vendor/src/a" "$t/vendor/src/b"
    printf 'a  tar  https://x/a.tgz\nb  git  https://x/b  deadbeef\n' > "$t/vendor/MANIFEST.txt"
    printf 'name\tspdx\tevidence\tnote\na\tMIT\tLICENSE\t\nb\tApache-2.0\tupstream\tslimmed; no license file\n' > "$t/vendor/LICENSES.tsv"
    echo "MIT" > "$t/vendor/src/a/LICENSE"
    cp LICENSE "$t/LICENSE"
    check "$t" >/dev/null 2>&1 && { echo "  正控(好樹必綠)           PASS"; pass=$((pass+1)); } || { echo "  正控(好樹必綠)           FAIL"; fail=$((fail+1)); }
    neg() { # neg <label> <斷言壞形存在的指令>
        local label="$1"; shift
        if ! "$@"; then echo "  負控(${label})  FAIL:壞形不存在"; fail=$((fail+1)); return; fi
        check "$t" >/dev/null 2>&1 && { echo "  負控(${label})  FAIL:壞形竟綠"; fail=$((fail+1)); } || { echo "  負控(${label})  PASS(必紅)"; pass=$((pass+1)); }
    }
    # 鐵 5:斷言一律「產物寫檔,再對檔案 grep」— `check | grep -q` 會讓 check 吃 SIGPIPE(141)
    # 讓對照失真;`neg … awk | grep -q` 則會把管線接到整個 neg 呼叫、吞掉它的輸出(兩者皆 2026-12-27 實證)。
    i=0
    tsv="$t/vendor/LICENSES.tsv"; chk="$t/check.out"
    # 1 刪一列(MANIFEST 來源無授權列)
    grep -v '^b	' "$tsv" > "$t/x" && mv "$t/x" "$tsv"; i=$((i+1))
    neg "MANIFEST 來源缺列" grep -qx 'b  git  https://x/b  deadbeef' "$t/vendor/MANIFEST.txt"
    check "$t" > "$chk" 2>&1
    grep -q 'L1 MANIFEST 來源 b' "$chk" || { echo "    (期望的 L1 反向訊息未出現)"; fail=$((fail+1)); }
    # 2 多一列(不在 MANIFEST)
    printf 'z\tMIT\tLICENSE\t\n' >> "$tsv"
    neg "多出不在 MANIFEST 的列" grep -qx 'z	MIT	LICENSE	' "$tsv"
    check "$t" > "$chk" 2>&1
    grep -q 'L1 LICENSES.tsv 列 z' "$chk" || { echo "    (期望的 L1 訊息未出現)"; fail=$((fail+1)); }
    awk '!/^z\t/' "$tsv" > "$t/x" && mv "$t/x" "$tsv"
    # 3 spdx 空
    printf 'b\t\tupstream\tslimmed; no license file\n' >> "$tsv"
    awk -F'\t' '$1=="b" && $2==""' "$tsv" > "$t/x.txt"
    neg "spdx 欄為空" grep -q b "$t/x.txt"
    # 4 evidence 檔不存在
    awk -F'\t' 'BEGIN{OFS="\t"} $1=="b"{$2="Apache-2.0"} {print}' "$tsv" > "$t/x" && mv "$t/x" "$tsv"
    awk -F'\t' 'BEGIN{OFS="\t"} $1=="a"{$3="COPYING"} {print}' "$tsv" > "$t/x" && mv "$t/x" "$tsv"
    awk -F'\t' '$1=="a"&&$3=="COPYING"' "$tsv" > "$t/x.txt"
    neg "evidence 檔不存在" test ! -e "$t/vendor/src/a/COPYING"
    grep -q a "$t/x.txt" || { echo "    (壞形未入表)"; fail=$((fail+1)); }
    check "$t" > "$chk" 2>&1
    grep -q 'L3 a 的 evidence 檔不存在' "$chk" || { echo "    (期望的 L3 訊息未出現)"; fail=$((fail+1)); }
    # 5 upstream 無 note
    awk -F'\t' 'BEGIN{OFS="\t"} $1=="a"{$3="upstream";$4=""} {print}' "$tsv" > "$t/x" && mv "$t/x" "$tsv"
    awk -F'\t' '$1=="a"&&$3=="upstream"&&$4==""' "$tsv" > "$t/x.txt"
    neg "evidence=upstream 無 note" grep -q a "$t/x.txt"
    # 6 LICENSE 不是 Apache 本文 / 缺
    cp LICENSE "$t/LICENSE"; awk -F'\t' 'BEGIN{OFS="\t"} $1=="a"{$3="LICENSE"} {print}' "$tsv" > "$t/x" && mv "$t/x" "$tsv"
    echo "MIT" > "$t/LICENSE"
    neg "LICENSE 非 Apache-2.0 本文" grep -qx MIT "$t/LICENSE"
    rm "$t/LICENSE"
    neg "repo 根缺 LICENSE" test ! -e "$t/LICENSE"
    echo "license-lint selftest: $((pass+fail)) / $((pass+fail)) 項 — pass ${pass} / fail ${fail}(正控 1 + 負控 7)"
    [ "$fail" -eq 0 ]
}

case "${1:-}" in
    --selftest) selftest ;;
    --root) shift; check "${1:?--root <dir>}" ;;
    -h|--help) usage; exit 0 ;;
    "") check . ;;
    *) echo "license-lint: 未知參數 $1" >&2; usage >&2; exit 2 ;;
esac
