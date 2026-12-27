#!/usr/bin/env bash
# tools/ihp-integrity.sh — external `pdk-ihp` 的完整性閘(**integrity only**;iteration2-plan B / Step 5a)
#
#   tools/ihp-integrity.sh                 # 對 vendor/external/pdk-ihp 檢查;rc 0 = 過(印一行 OK)
#   tools/ihp-integrity.sh --root <dir>    # 對另一份樹的副本檢查(selftest 用)
#   tools/ihp-integrity.sh --selftest      # 正控 1 + 負控 5(每個負控先斷言壞形存在,再斷言「必紅且原因正確」)
#
# 主張與 eda-cad-builder-rust 的 G6 相同、也只相同:**pdk-ihp repo 內容與它自己宣告的 hash 一致**。
#   I1 pdk.sha256 的每一列(11 列)都對得上 pdk/ 下的檔(sha256;路徑相對於 pdk/)
#   I2 samples/first-chip/expected.json 的 files{} 每一項都對得上 samples/first-chip/ 下的檔
#      (rust G6 以它自己 vendored 的 expected.json 的 processes.ihp.inputs 對同一批 pdk/ 檔;兩組 pin
#       逐檔相同 — 2026-12-27 以 python 比對一次,見 commit 訊息;本閘只主張本 repo 自己宣告的 hash)
#   I3 pdk.sha256 列數 == 11(fewer rows = 靜默縮水的清單;hash 全對也可能少檔)
# 本 repo **沒有 IHP 消費者**(沒有 IHP flow / builder);消費者出現時另開 gate,不在這裡膨脹主張。
# 純 bash 3.2 + shasum(容器 = GNU coreutils sha256sum亦可:兩者皆試);不觸網。
set -uo pipefail
cd "$(dirname "$0")/.." || exit 2

sha() { # sha <file> → sha256(跨 macOS shasum / Linux sha256sum)
    if command -v shasum >/dev/null 2>&1; then shasum -a 256 "$1" | awk '{print $1}'
    else sha256sum "$1" | awk '{print $1}'; fi
}

check() { # check <root-of-pdk-ihp> → 結果印 stdout;rc 0/1
    local r="$1" fails=0 n=0 okc=0 sib=0 want got f
    if [ ! -f "$r/pdk.sha256" ] || [ ! -f "$r/samples/first-chip/expected.json" ]; then
        echo "FAIL: pdk-ihp 完整性:$r 不是 pdk-ihp 的 checkout(缺 pdk.sha256 / samples/first-chip/expected.json)— git submodule update --init vendor/external/pdk-ihp"
        return 1
    fi
    # I1 + I3
    while read -r want f; do
        [ -n "${want:-}" ] || continue
        n=$((n+1))
        [ -f "$r/pdk/$f" ] || { echo "FAIL: I1 pdk/$f 不存在(pdk.sha256 有列、樹上無檔)"; fails=1; continue; }
        got=$(sha "$r/pdk/$f")
        [ "$got" = "$want" ] && okc=$((okc+1)) || { echo "FAIL: I1 pdk/$f sha256 ${got:0:12}… ≠ pdk.sha256 ${want:0:12}…"; fails=1; }
    done < "$r/pdk.sha256"
    if [ "$n" -ne 11 ]; then echo "FAIL: I3 pdk.sha256 有 $n 列(契約 = 11)"; fails=1; fi
    # I2:expected.json 的 files{"<name>": "<sha64>"} — 只讀 "files": { … } 這一個物件(狀態機;本檔其他區
    # (steps / processes)也有 "key": "sha" 對,整檔 regex 會誤抓 — 2026-12-27 自踩)。純 awk,不依賴 python。
    while IFS=$'\t' read -r want f; do
        if [ ! -f "$r/samples/first-chip/$f" ]; then
            # 宣告了、本 repo 卻沒有的檔:只允許一種情形 — 它屬於 sibling repo(rusteda first-chip 同一份
            # expected.json 跨兩個 PDK repo:sky130.design.json 隨 pdk-sky130 出貨),且 sibling 以**同一 hash** pin 它。
            # 這是列名的豁免(不是「檔案不存在就算了」):sibling 缺 / hash 不同 / 其他檔案 → FAIL。
            if [ "$f" = "${IHP_SIBLING_FILE:-sky130.design.json}" ] && [ -f "${IHP_SIBLING_EXPECTED:-}" ] \
               && grep -q "\"$f\": \"$want\"" "$IHP_SIBLING_EXPECTED"; then
                sib=$((sib+1)); continue
            fi
            echo "FAIL: I2 samples/first-chip/$f 不存在(expected.json files 有列;非豁免檔或 sibling 未以同 hash pin 它)"; fails=1; continue
        fi
        got=$(sha "$r/samples/first-chip/$f")
        [ "$got" = "$want" ] || { echo "FAIL: I2 samples/first-chip/$f sha256 ${got:0:12}… ≠ expected.json ${want:0:12}…"; fails=1; }
    done < <(awk '
        /"files"[ \t]*:[ \t]*\{/ { inf = 1; next }
        inf && /^[ \t]*\}/ { inf = 0 }
        inf && match($0, /"[^"]+"[ \t]*:[ \t]*"[0-9a-f]{64}"/) {
            s = substr($0, RSTART, RLENGTH)
            match(s, /"[0-9a-f]{64}"/); v = substr(s, RSTART + 1, RLENGTH - 2)
            k = s; sub(/[ \t]*:[ \t]*"[0-9a-f]{64}"$/, "", k); sub(/^"/, "", k); sub(/"$/, "", k)
            print v "\t" k }' "$r/samples/first-chip/expected.json")
    if [ "$fails" -eq 0 ]; then
        echo "OK: pdk-ihp 完整性(integrity only;I1 pdk.sha256 ${okc}/${n}、I2 expected.json files 全對[${sib} 件由 sibling pdk-sky130 以同 hash pin]、I3 11 列;本 repo 尚無 IHP 消費者)"
        return 0
    fi
    return 1
}

selftest() {
    local t pass=0 fail=0 out f; t="$(mktemp -d "${TMPDIR:-/tmp}/ihp.XXXXXX")"; trap 'rm -rf "$t"' RETURN
    if [ ! -f vendor/external/pdk-ihp/pdk.sha256 ]; then echo "ihp-integrity selftest: SKIP(vendor/external/pdk-ihp 未初始化)"; return 0; fi
    fresh() { rm -rf "$t/ihp"; cp -R vendor/external/pdk-ihp "$t/ihp"; }   # cp -R 進已存在目錄會「巢狀」— 必先清
    out="$t/out.txt"
    fresh; check "$t/ihp" > "$out" 2>&1 && { echo "  正控(原樹必綠)                         PASS"; pass=$((pass+1)); } || { echo "  正控(原樹必綠)  FAIL"; cat "$out"; fail=$((fail+1)); }
    neg() { # neg <label> <期望出現的 FAIL 原因 regex> <壞形存在斷言…>
        local label="$1" pat="$2"; shift 2
        if ! "$@"; then echo "  負控(${label})  FAIL:壞形不存在"; fail=$((fail+1)); return; fi
        check "$t/ihp" > "$out" 2>&1 && { echo "  負控(${label})  FAIL:壞形竟綠"; fail=$((fail+1)); return; }
        grep -qE "$pat" "$out" 2>/dev/null || { echo "  負控(${label})  FAIL:紅了但不是預期原因(期望 ${pat}):$(head -1 "$out" | cut -c1-80)"; fail=$((fail+1)); return; }
        echo "  負控(${label})  PASS(必紅,原因正確)"; pass=$((pass+1))
    }
    # 1 竄改一個 PDK 檔
    fresh; f=$(awk 'NR==1 {print $2}' "$t/ihp/pdk.sha256"); printf 'X' >> "$t/ihp/pdk/$f"
    neg "I1 PDK 檔被竄改" '^FAIL: I1 ' grep -q X "$t/ihp/pdk/$f"
    # 2 竄改 sample 檔
    fresh; printf 'Y' >> "$t/ihp/samples/first-chip/counter.sv"
    neg "I2 sample 檔被竄改" '^FAIL: I2 ' grep -q Y "$t/ihp/samples/first-chip/counter.sv"
    # 3 清單縮水(刪一列;hash 全對)
    fresh; awk 'NR>1' "$t/ihp/pdk.sha256" > "$t/x" && mv "$t/x" "$t/ihp/pdk.sha256"
    neg "I3 pdk.sha256 少一列" '^FAIL: I3 ' test "$(grep -c . "$t/ihp/pdk.sha256")" -eq 10
    # 4 expected.json 宣告的 sample 檔在樹上被移除
    fresh; rm "$t/ihp/samples/first-chip/counter.sdc"
    neg "I2 sample 檔被移除" '^FAIL: I2 samples/first-chip/counter[.]sdc 不存在' test ! -e "$t/ihp/samples/first-chip/counter.sdc"
    # 5 sibling 以**不同 hash** pin 同名檔(豁免失效)
    fresh; printf '{"files": {"sky130.design.json": "%064d"}}\n' 7 > "$t/sibling.json"
    neg5() { local save="$IHP_SIBLING_EXPECTED"; IHP_SIBLING_EXPECTED="$t/sibling.json"; neg "I2 sibling hash 不符 → 豁免失效" '^FAIL: I2 samples/first-chip/sky130[.]design[.]json 不存在' grep -q 0000007 "$t/sibling.json"; IHP_SIBLING_EXPECTED="$save"; }
    neg5
    echo "ihp-integrity selftest: $((pass+fail)) / $((pass+fail)) 項 — pass ${pass} / fail ${fail}(正控 1 + 負控 5)"
    [ "$fail" -eq 0 ]
}

case "${1:-}" in
    --selftest) IHP_SIBLING_EXPECTED="${IHP_SIBLING_EXPECTED:-$PWD/vendor/external/pdk-sky130/rusteda-e7a6777d/samples/first-chip/expected.json}" selftest ;;
    --root) shift; check "${1:?--root <dir>}" ;;
    -h|--help) sed -n '2,/^set -uo/p' "$0" | sed '$d'; exit 0 ;;
    "")  IHP_SIBLING_EXPECTED="${IHP_SIBLING_EXPECTED:-$PWD/vendor/external/pdk-sky130/rusteda-e7a6777d/samples/first-chip/expected.json}"
         if [ -d vendor/external/pdk-ihp ]; then check vendor/external/pdk-ihp
         else echo "FAIL: 缺 vendor/external/pdk-ihp — git submodule update --init vendor/external/pdk-ihp"; exit 1; fi ;;
    *) echo "ihp-integrity: 未知參數 $1" >&2; exit 2 ;;
esac
