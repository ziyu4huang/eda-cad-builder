#!/usr/bin/env bash
# tools/submodule-lint.sh — external submodule 契約(family rule,docs/external-repos.md §0b;
# 對齊 eda-cad-builder-rust audit A6):
#   S1 每個 .gitmodules 條目的 url 是**相對**的(../<repo>)— 整個 eda-cad-builder-* 家族從同一個
#      clone / 本機 mirror 都能解析,之後搬 org 也不必改 URL。
#   S2 path = vendor/external/<name>,section 名 = path,url = ../eda-cad-builder-<name>(新 external
#      <name> = <kind>-<name>;既有例外 cvdp-heavy → bench-cvdp-heavy、klayout 無 kind)。
#   S3 vendor/EXTERNAL.txt 每列 <name> 恰對應一個 submodule;該 submodule 的 **index gitlink**
#      (mode 160000)== EXTERNAL.txt 的 commit(離線可比;未初始化的 submodule 也擋得住)。
#   S4 反向:每個 submodule 都有 EXTERNAL.txt 列(文件性 pin 不得漏記)。
#   tools/submodule-lint.sh --selftest   正控 1 + 負控 5(臨時 git repo,零網路)
#   tools/submodule-lint.sh --root <dir> 对另一份樹檢查
# 純 bash 3.2 + git(標準 Linux 映像無 git → SKIP 帶理由);不觸網。注意:bash 3.2 在 C locale 會把緊接變數名後的多位元組
# 字元吃進變數名 → 變數後接非 ASCII 一律 ${var}(docs/pitfalls.md)。
set -uo pipefail

check() { # check <root> → 結果印 stdout;rc 0/1
    local root="$1" fails=0 gm ex n=0
    # 標準 Linux 映像刻意不含 git,容器內的樹也是 git archive(無 .git)— 與 audit 其他 git 相關檢查同樣 SKIP 帶理由;
    # 把關落在有 git 工作樹的 host 端 audit(2026-12-27 linux-step34b:20 行 git: command not found 假紅)。
    if ! command -v git >/dev/null 2>&1 || ! git -C "$root" rev-parse --is-inside-work-tree >/dev/null 2>&1; then
        echo "SKIP: external submodule 契約(非 git 工作樹或無 git — 容器 / archive 樹;host 端 audit 把關)"
        return 0
    fi
    gm="$root/.gitmodules"; ex="$root/vendor/EXTERNAL.txt"
    [ -f "$gm" ] || { echo "FAIL: 缺 ${gm}"; return 1; }
    [ -f "$ex" ] || { echo "FAIL: 缺 ${ex}(vendor/EXTERNAL.txt)"; return 1; }
    # S1 + S2 + S3(逐 submodule)
    local sec path url name want commit gl
    while IFS= read -r sec; do
        # bash 3.2 mis-parses "${var#[submodule ...]}" (bracket treated as a glob class) -> fixed offset: `[submodule "` = 12 chars
        sec="${sec:12}"; sec="${sec%\"]}"
        n=$((n+1))
        path=$(git config -f "$gm" --get "submodule.${sec}.path" || true)
        url=$(git config -f "$gm" --get "submodule.${sec}.url" || true)
        name=$(basename "$path")
        # S1
        case "$url" in
            ../*) ;;
            *) echo "FAIL: S1 submodule ${sec} 的 url 不是相對路徑(須為 ../<repo>):${url}"; fails=1 ;;
        esac
        # S2
        [ "$sec" = "$path" ] || { echo "FAIL: S2 section 名 ${sec} ≠ path ${path}"; fails=1; }
        if [ "$path" != "vendor/external/${name}" ]; then echo "FAIL: S2 path 須為 vendor/external/<name>:${path}"; fails=1; fi
        # 命名:新 external 一律 <kind>-<name>(路徑與 repo 同名)。兩個既有例外(built before the rule,
        # 改路徑會動到產生器 / 產生的 taskpack → 登記為債,docs/repo-family-plan.md §4):
        #   cvdp-heavy → repo eda-cad-builder-bench-cvdp-heavy;klayout 無 kind 前綴。
        repo="$name"
        [ "$name" = cvdp-heavy ] && repo="bench-cvdp-heavy"
        want="../eda-cad-builder-${repo}"
        [ "$url" = "$want" ] || { echo "FAIL: S1/S2 ${name}: url ${url} ≠ ${want} — repo 須為 eda-cad-builder-<name>"; fails=1; }
        # S3
        commit=$(awk -v n="$name" '$1==n {print $3; exit}' "$ex")
        if [ -z "$commit" ]; then echo "FAIL: S3 submodule ${name} 在 vendor/EXTERNAL.txt 沒有對應列"; fails=1; continue; fi
        gl=$(git -C "$root" ls-files -s -- "$path" | awk '$1=="160000" {print $2}')
        if [ -z "$gl" ]; then echo "FAIL: S3 ${path} 在 index 不是 gitlink(mode 160000)— 要 git add vendor/external/${name}"; fails=1
        elif [ "$gl" != "$commit" ]; then echo "FAIL: S3 ${name}:index gitlink ${gl:0:9} ≠ EXTERNAL.txt commit ${commit:0:9}(git add vendor/external/${name} 或改 EXTERNAL.txt)"; fails=1; fi
    done < <(grep '^\[submodule "' "$gm")
    # S4
    while read -r name _ commit; do
        case "${name:-}" in ''|\#*) continue ;; esac
        if ! grep -q "^\[submodule \"vendor/external/${name}\"\]" "$gm"; then
            echo "FAIL: S4 EXTERNAL.txt 列 ${name} 沒有對應的 .gitmodules 條目"; fails=1
        fi
    done < "$ex"
    if [ "$fails" -eq 0 ]; then
        echo "PASS: external submodule 契約(${n} 個 submodule:S1 相對 URL、S2 命名/路徑(1 個既有例外)、S3 gitlink = EXTERNAL.txt、S4 反向)"
        return 0
    fi
    return 1
}

selftest() { # 臨時 git repo:2 個假 gitlink(mode 160000,不需物件、零網路)
    local t pass=0 fail=0 out
    if ! command -v git >/dev/null 2>&1; then echo "SKIP: submodule-lint selftest(無 git — 容器 / archive 樹)"; return 0; fi
    t="$(mktemp -d "${TMPDIR:-/tmp}/sublint.XXXXXX")"; trap 'rm -rf "$t"' RETURN
    git init -q "$t"; mkdir -p "$t/vendor/external"
    printf '[submodule "vendor/external/pdk-sky130"]\n\tpath = vendor/external/pdk-sky130\n\turl = ../eda-cad-builder-pdk-sky130\n[submodule "vendor/external/klayout"]\n\tpath = vendor/external/klayout\n\turl = ../eda-cad-builder-klayout\n' > "$t/.gitmodules"
    printf 'pdk-sky130  https://github.com/x/eda-cad-builder-pdk-sky130  %s\nklayout  https://github.com/x/eda-cad-builder-klayout  %s\n' 1111111111111111111111111111111111111111 2222222222222222222222222222222222222222 > "$t/vendor/EXTERNAL.txt"
    git -C "$t" update-index --add --cacheinfo 160000,1111111111111111111111111111111111111111,vendor/external/pdk-sky130
    git -C "$t" update-index --add --cacheinfo 160000,2222222222222222222222222222222222222222,vendor/external/klayout
    out="$t/out.txt"
    check "$t" > "$out" 2>&1 && { echo "  正控(相對 URL + gitlink 對齊 必綠)        PASS"; pass=$((pass+1)); } || { echo "  正控(相對 URL + gitlink 對齊 必綠)        FAIL"; cat "$out"; fail=$((fail+1)); }
    neg() { # neg <label> <壞形存在斷言…>
        local label="$1"; shift
        if ! "$@"; then echo "  負控(${label})  FAIL:壞形不存在"; fail=$((fail+1)); return; fi
        check "$t" > "$out" 2>&1 && { echo "  負控(${label})  FAIL:壞形竟綠"; fail=$((fail+1)); } || { echo "  負控(${label})  PASS(必紅)"; pass=$((pass+1)); }
    }
    local gm="$t/.gitmodules"
    # 1 絕對 URL
    git config -f "$gm" submodule.vendor/external/klayout.url https://github.com/x/eda-cad-builder-klayout
    neg "絕對 URL" grep -q "url = https://github.com" "$gm"
    git config -f "$gm" submodule.vendor/external/klayout.url ../eda-cad-builder-klayout
    # 2 url 指到不同 repo(名稱不符)
    git config -f "$gm" submodule.vendor/external/klayout.url ../eda-cad-builder-klayout-x
    neg "url ≠ ../eda-cad-builder-<name>" grep -q "klayout-x" "$gm"
    git config -f "$gm" submodule.vendor/external/klayout.url ../eda-cad-builder-klayout
    # 3 EXTERNAL.txt 缺列
    grep -v "^klayout" "$t/vendor/EXTERNAL.txt" > "$t/x" && mv "$t/x" "$t/vendor/EXTERNAL.txt"
    neg "EXTERNAL.txt 缺列" test "$(grep -c . "$t/vendor/EXTERNAL.txt")" -eq 1
    # 4 gitlink ≠ commit
    printf 'klayout  https://github.com/x/eda-cad-builder-klayout  %s\n' 3333333333333333333333333333333333333333 >> "$t/vendor/EXTERNAL.txt"
    neg "gitlink ≠ EXTERNAL.txt commit" grep -q 333333 "$t/vendor/EXTERNAL.txt"
    # 5 不是 gitlink(目錄存在但 index 無 160000)
    git -C "$t" update-index --force-remove vendor/external/klayout
    printf 'klayout  https://github.com/x/eda-cad-builder-klayout  %s\n' 2222222222222222222222222222222222222222 > "$t/vendor/EXTERNAL.txt"
    printf 'pdk-sky130  https://github.com/x/eda-cad-builder-pdk-sky130  %s\n' 1111111111111111111111111111111111111111 >> "$t/vendor/EXTERNAL.txt"
    neg "index 無 gitlink" test -z "$(git -C "$t" ls-files -s -- vendor/external/klayout)"
    # 6 多出不在 .gitmodules 的列
    git -C "$t" update-index --add --cacheinfo 160000,2222222222222222222222222222222222222222,vendor/external/klayout
    printf 'pdk-ihp  https://github.com/x/eda-cad-builder-pdk-ihp  %s\n' 4444444444444444444444444444444444444 >> "$t/vendor/EXTERNAL.txt"
    neg "EXTERNAL.txt 多出無 submodule 的列" grep -q "^pdk-ihp" "$t/vendor/EXTERNAL.txt"
    echo "submodule-lint selftest: $((pass+fail)) / $((pass+fail)) 項 — pass ${pass} / fail ${fail}(正控 1 + 負控 6)"
    [ "$fail" -eq 0 ]
}

case "${1:-}" in
    --selftest) selftest ;;
    --root) shift; check "${1:?--root <dir>}" ;;
    -h|--help) sed -n '2,/^set -uo/p' "$0" | sed '$d'; exit 0 ;;
    "") cd "$(dirname "$0")/.." || exit 2; check . ;;
    *) echo "submodule-lint: 未知參數 $1" >&2; exit 2 ;;
esac
