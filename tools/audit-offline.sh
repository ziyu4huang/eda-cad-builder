#!/usr/bin/env bash
# tools/audit-offline.sh — 離線性稽核:確認建置路徑零網路操作
# (vendor 已就地化;build.sh/builder/* 不應含任何 fetch/curl/wget/git clone)
set -e
cd "$(dirname "$0")/.."
fails=0
patterns='(curl|wget)[[:space:]]|git[[:space:]]+(clone|fetch|pull|submodule[[:space:]]+update)|https?://(ftp\.gnu|github\.com|gitlab|pkgconf|intra2net|zlib\.net|distfiles|people\.eecs)'

# 排除 vendor.sh(它本來就是「有網路機」專用)與文件
hits=$(grep -rEn "$patterns" tools/build.sh tools/pack.sh tools/verify.sh tools/regression.sh tools/baseline.sh builder/ 2>/dev/null || true)
if [ -n "$hits" ]; then
    echo "FAIL: 建置路徑發現疑似網路操作:"
    echo "$hits"
    fails=1
else
    echo "PASS: tools/build.sh + builder/* 零網路操作"
fi

# components.tsv 校驗(組件單一真相來源:唯一性/builder 對應/deps 已定義/來源 ∈ MANIFEST)
if ! tools/build.sh --check; then
    fails=1
fi
# unit 歸屬檢查(P6):每個 tracked path 恰屬一 unit — 新增 vendor/檔案漏歸屬在此現形
if ! tools/build.sh --check-units; then
    fails=1
fi

# vendor 完整性:每個 MANIFEST 項目都要在 vendor/src 有實體
# sparse checkout 樹(partial clone,見 docs/repo-layout.md §3):未 checkout 的
# 來源是預期狀態 → 記 SKIP 不算 FAIL(末行彙報未檢查數)
sparse_mode=0
[ "$(git config --bool core.sparseCheckout 2>/dev/null || echo false)" = "true" ] && sparse_mode=1
sparse_skipped=0
while read -r line; do
    name=$(echo "$line" | awk '{print $1}')
    if [ ! -d "vendor/src/$name" ]; then
        if [ "$sparse_mode" -eq 1 ]; then
            sparse_skipped=$((sparse_skipped+1))
            continue
        fi
        echo "FAIL: vendor/src/$name 缺失"
        fails=1
    elif [ -z "$(ls -A "vendor/src/$name" 2>/dev/null)" ]; then
        echo "FAIL: vendor/src/$name 缺失或空"
        fails=1
    fi
done < vendor/MANIFEST.txt
[ "$sparse_skipped" -gt 0 ] && echo "SKIP: $sparse_skipped 個來源未 checkout(sparse 樹)— 完整性檢查只涵蓋已 checkout 部分"

# MANIFEST 衛生:不得有重複條目(fetch 曾把 cmake/boringssl 各 append 兩次)
dups=$(awk '{print $1}' vendor/MANIFEST.txt | sort | uniq -d)
if [ -n "$dups" ]; then
    echo "FAIL: MANIFEST.txt 重複條目:$(echo $dups)"
    fails=1
fi

# 反向完整性:每個 vendor/src 來源目錄都要被 MANIFEST 記錄
# (抓「新增了來源卻漏記」的洞;fixture 來源快取 <name>-fixture 走
#  tools/make_*_fixture.sh 慣例,不在 MANIFEST 管轄)
for d in vendor/src/*/; do
    name=$(basename "$d")
    case "$name" in *-fixture) continue ;; esac
    if ! awk '{print $1}' vendor/MANIFEST.txt | grep -qx "$name"; then
        echo "FAIL: vendor/src/$name 未記錄於 MANIFEST.txt"
        fails=1
    fi
done
[ $fails -eq 0 ] && echo "PASS: vendor/src 與 MANIFEST.txt 雙向一致($(grep -c . vendor/MANIFEST.txt) 個來源)"

# 授權契約(R1,docs/repo-family-plan.md Step 2):每個 MANIFEST 來源在 vendor/LICENSES.tsv
# 恰有一列人工確認過的授權(雙向、spdx 非空、evidence 檔存在或附註 upstream)、repo 根
# LICENSE = Apache-2.0。tools/license-lint.sh --selftest = 本閘的對照測試(正控 1 + 負控 7)。
# 輸出寫檔再判定(鐵 5)。
lc_out="$(mktemp "${TMPDIR:-/tmp}/license-lint.XXXXXX")"
set +e
tools/license-lint.sh --selftest > "$lc_out" 2>&1; rc1=$?
tools/license-lint.sh >> "$lc_out" 2>&1; rc2=$?
set -e
if [ "$rc1" -ne 0 ] || [ "$rc2" -ne 0 ]; then
    cat "$lc_out"
    echo "FAIL: 授權契約(selftest rc=${rc1} / lint rc=${rc2})"
    fails=1
else
    grep -E '^license-lint selftest:|^PASS: 授權契約' "$lc_out" | sed 's/^/      /'
    echo "PASS: 授權契約(license-lint L1–L4;vendor/LICENSES.tsv 人工確認;selftest 正控 1 + 負控 7)"
fi
rm -f "$lc_out"

# tracked↔磁碟檔數一致(抓 gitignore-swallow:上游 .gitignore 規則把必需檔吞掉沒
# add — Phase 5 numpy 就栽過 22 檔)。磁碟端 prune 巢狀上游 .git 殘留(vendor
# fetch 遺留,git 不可能追蹤);不適用:sparse 樹、無 git 環境(Linux 容器,鐵則:
# 前置不含 git)、archive 樹(有 git binary 但不在 git 工作樹內 — darwin 酸測實證)
in_git_tree=$(git rev-parse --is-inside-work-tree 2>/dev/null || echo false)
if [ "$sparse_mode" -eq 0 ] && [ "$in_git_tree" = "true" ]; then
    count_mismatch=0
    while read -r line; do
        name=$(echo "$line" | awk '{print $1}')
        d="vendor/src/$name"
        [ -d "$d" ] || continue
        tracked=$(git ls-files "$d" | wc -l | tr -d ' ')
        on_disk=$(find "$d" -name .git -prune -o \( -type f -o -type l \) -print | wc -l | tr -d ' ')
        if [ "$tracked" -ne "$on_disk" ]; then
            echo "FAIL: vendor/src/$name tracked=$tracked vs 磁碟=$on_disk(gitignore-swallow 或檔案遺漏)"
            echo "      定位:(cd $d && find . -name .git -prune -o \\( -type f -o -type l \\) -print | sort) 與 git ls-files 比對;git check-ignore -v 找吞檔規則"
            count_mismatch=$((count_mismatch+1))
            fails=1
        fi
    done < vendor/MANIFEST.txt
    [ "$count_mismatch" -eq 0 ] && echo "PASS: tracked = 磁碟檔數($(grep -c . vendor/MANIFEST.txt) 來源逐一比對,防 gitignore-swallow)"
else
    echo "SKIP: tracked↔磁碟檔數檢查(sparse 樹或無 git 環境不適用)"
fi

# vendor 純淨性:不得殘留任何建置產物(in-source 建置會汙染 vendor)
artifacts=$(find vendor/src \( -name config.status -o -name config.log -o -name config.cache \
    -o -name .libs -o -name bin.v2 -o -name CMakeCache.txt -o -name conftest \! -name conftest.\* \) 2>/dev/null | head -10)
if [ -n "$artifacts" ]; then
    echo "FAIL: vendor/src 有建置殘留:"
    echo "$artifacts"
    fails=1
else
    echo "PASS: vendor/src 無建置產物殘留"
fi

# patch 系列可重放性:patches/<comp>/NNNN-*.patch 必須能在 vendor/src/<comp>
# (slim 基準樹)上乾淨重放 — pin 漂移或 patch 過時在此紅燈,升級上游前先過這關
# (慣例與 rebase 流程見 patches/README.md;工具 tools/patch-replay.sh)
if command -v patch >/dev/null 2>&1; then
    if ! tools/patch-replay.sh --check-all; then
        fails=1
    fi
else
    echo "SKIP: patch 系列重放檢查(無 patch binary)"
fi

# taskpack 契約靜態檢查(嚴格版:verifier 殼必須已安裝)— 子代理在隔離工作樹自檢全綠、
# 交回來的 pack 卻跑不了 ab.py 的形態實證過四種(缺 top 欄、純數字題名、殼不存在、
# 沒執行權限),整合前由 tools/dispatch.ts 以整合前模式把關;這裡是主樹的最後一道。
# 輸出寫檔再判定(鐵 5);tools/dispatch.ts selftest = 本閘的對照測試(壞題必擋)。
lint_out="$(mktemp "${TMPDIR:-/tmp}/tp-lint.XXXXXX")"   # 可攜:BSD `mktemp -t name` 在 GNU mktemp 是「模板至少 3 個 X」→ 炸(2026-12-21 Linux audit 實證)
set +e
tools/taskpack-lint.sh > "$lint_out" 2>&1
rc=$?
set -e
cat "$lint_out"; rm -f "$lint_out"
if [ "$rc" -ne 0 ]; then
    echo "FAIL: taskpack 契約檢查(rc=$rc)"
    fails=1
fi

# 教訓帳本契約(docs/lessons.tsv = 自我改進迴圈 v2 的進料;docs/self-improve-plan-v2.md SDL0):
# 每列失效必須有落點(tool / skill / pitfall / debt)、landed 必有驗證平台、同一根因復發
# 不得再以文字標 landed(E13)、open(未分流草稿)= 0 才准 commit、**列數不得少於 HEAD 版**
# (E15 只增不減 — 2026-12-22 清空事故:0 列帳本 lint 綠、audit 也會綠)。純 bash 3.2 + awk
# (容器無 python 也能跑);tools/lesson-lint.sh --selftest = 本閘的對照測試(正控 1 +
# 負控 11,每個壞形必紅)。輸出寫檔再判定(鐵 5)。
ll_min=-1
if git cat-file -e HEAD:docs/lessons.tsv 2>/dev/null; then
    ll_min=$(git show HEAD:docs/lessons.tsv | grep -cE '^L[0-9][0-9][0-9][0-9]' || true)
fi
ll_out="$(mktemp "${TMPDIR:-/tmp}/lesson-lint.XXXXXX")"
set +e
tools/lesson-lint.sh --selftest > "$ll_out" 2>&1; rc1=$?
tools/lesson-lint.sh --max-open 0 --min-rows "$ll_min" >> "$ll_out" 2>&1; rc2=$?
set -e
if [ "$rc1" -ne 0 ] || [ "$rc2" -ne 0 ]; then
    cat "$ll_out"
    echo "FAIL: 教訓帳本契約(selftest rc=${rc1} / lint rc=${rc2})"
    fails=1
else
    grep -E '^lesson-lint selftest:|^lessons:' "$ll_out" | sed 's/^/      /'
    echo "PASS: 教訓帳本契約(lesson-lint E1–E15、open = 0、列數 ≥ HEAD ${ll_min};selftest 正控 1 + 負控 11)"
fi
rm -f "$ll_out"

# skill 契約 + 覆蓋矩陣 + 閘登錄表(SDL2;docs/self-improve-plan-v2.md):
#   tools/skill-lint.sh  — .agents/skills/*/SKILL.md:front-matter 觸發契約、路徑 / skill 必存在、
#                          每條編號規則必引用日期 / 路徑 / fixture / 閘(selftest = 正控 1 + 負控 5)
#   tools/coverage-gen.sh --check — docs/coverage.md 必須等於產生器輸出(過期 = 紅)
#   tools/verify-gates.sh static  — verify.sh 每個 ok/run 呼叫點都在 tools/verify-gates.tsv
#                          (加了閘卻沒重捕登錄表 = 紅;完整動態比對 = tools/verify-gates.sh check,跑 verify 一次)
#   tools/verify-gates.sh platform-rows — 本平台在每個平台條件閘站點(PLATFORM_SITES)都有變體列
#                          (iteration2-plan A6 / L0098:只在一個平台 capture 過 → 另一平台 verify 永遠 exit 1)
sk_out="$(mktemp "${TMPDIR:-/tmp}/skill-lint.XXXXXX")"
set +e
tools/skill-lint.sh --selftest > "$sk_out" 2>&1; rc1=$?
tools/skill-lint.sh >> "$sk_out" 2>&1; rc2=$?
tools/coverage-gen.sh --check >> "$sk_out" 2>&1; rc3=$?
tools/verify-gates.sh static >> "$sk_out" 2>&1; rc4=$?
tools/verify-gates.sh platform-rows >> "$sk_out" 2>&1; rc5=$?
set -e
if [ "$rc1" -ne 0 ] || [ "$rc2" -ne 0 ] || [ "$rc3" -ne 0 ] || [ "$rc4" -ne 0 ] || [ "$rc5" -ne 0 ]; then
    cat "$sk_out"
    echo "FAIL: skill 契約 / 覆蓋矩陣 / 閘登錄表(selftest rc=${rc1} / lint rc=${rc2} / coverage rc=${rc3} / registry rc=${rc4} / platform-rows rc=${rc5})"
    fails=1
else
    grep -E '^skill-lint selftest:|^skill-lint: |^PASS: coverage|^static: |^platform-rows: ' "$sk_out" | sed 's/^/      /'
    echo "PASS: skill 契約(skill-lint S1–S4;selftest 正控 1 + 負控 5)+ 覆蓋矩陣新鮮 + 閘登錄表靜態一致 + 本平台變體列齊"
fi
rm -f "$sk_out"

# 可重建檔案不得被追蹤(鐵則:本 repo 工具/run 會重生的檔案只活在工作樹 +
# .gitignore)。實證:results.xml(cocotb 每跑重生)兩度被 add 掃進 git、pyyaml
# 樹混進本機建置的 .pyc — 上游不會帶 cpython-3xx 位元碼,全是本機殘留。
# 全域掃「絕對異常」模式;產物類副檔名只掃非 vendor 帶 — vendor/src 的上游
# 測試資料與 -fixture 來源快取(鐵則 3 慣例)不在此限。非 git 環境 SKIP
# (與 tracked↔磁碟檔數檢查同條件)。
if [ "$in_git_tree" = "true" ]; then
    global_bad=$(git ls-files | grep -E '(^|/)results\.xml$|(^|/)\.DS_Store$|(^|/)core$|nohup\.out$|__pycache__/|\.pyc$' || true)
    nonvendor_bad=$(git ls-files | grep -v '^vendor/src/' | grep -E '\.(o|a|so|dylib|dll|exe|orig|rej|swp)$' || true)
    if [ -n "$global_bad" ] || [ -n "$nonvendor_bad" ]; then
        echo "FAIL: 追蹤了可重建/產物類檔案(可重建的不進 git):"
        [ -n "$global_bad" ] && echo "$global_bad"
        [ -n "$nonvendor_bad" ] && echo "$nonvendor_bad"
        fails=1
    else
        echo "PASS: 無可重建檔被追蹤(pyc/pycache/results.xml 全域;o/a/so/log/orig 非vendor)"
    fi
else
    echo "SKIP: 可重建檔掃描(非 git 工作樹不適用)"
fi

# external submodule 契約(docs/external-repos.md §0b family rules;對齊 eda-cad-builder-rust audit A6):
# 相對 URL、命名/路徑、index gitlink == EXTERNAL.txt commit、反向不漏列。純讀 index,離線可比,
# 未初始化的 submodule 也擋得住。tools/submodule-lint.sh --selftest = 對照測試(正控 1 + 負控 6)。
sm_out="$(mktemp "${TMPDIR:-/tmp}/submodule-lint.XXXXXX")"
set +e
tools/submodule-lint.sh --selftest > "$sm_out" 2>&1; rc1=$?
tools/submodule-lint.sh >> "$sm_out" 2>&1; rc2=$?
set -e
if [ "$rc1" -ne 0 ] || [ "$rc2" -ne 0 ]; then
    cat "$sm_out"
    echo "FAIL: external submodule 契約(selftest rc=${rc1} / lint rc=${rc2})"
    fails=1
else
    grep -E '^submodule-lint selftest:|^PASS: external submodule|^SKIP: ' "$sm_out" | sed 's/^/      /'
    if grep -q '^SKIP: external submodule' "$sm_out"; then
        echo "SKIP: external submodule 契約(非 git 工作樹 / 無 git — 容器 archive 樹;host 端 audit 把關 S1–S4)"
    else
        echo "PASS: external submodule 契約(submodule-lint S1–S4;selftest 正控 1 + 負控 6)"
    fi
fi
rm -f "$sm_out"

# external repo pins(vendor/EXTERNAL.txt;契約 docs/external-repos.md §2):
# mirror 在 → 驗 commit 對齊 pin + repo 自帶 manifest;缺 → SKIP 帶理由
# (mirror 是 gitignored 的本地實體,離線機以 tar/bundle 搬入;缺漏時消費組件
#  [pdk-sky130/klayout] 不在建置閉包 — builder 對缺失直接 die,這裡只記 SKIP)
ext_total=0; ext_skip=0; ext_check=0
while read -r name url commit manifest; do   # 第 4 欄 = manifest 檔名(預設 MANIFEST.sha256;pdk-ihp = pdk.sha256)
    case "$name" in ''|\#*) continue ;; esac
    # <manifest> = [<base-dir>:]<manifest 檔名>;清單內路徑相對於 base-dir(pdk-ihp 的 pdk.sha256 列的是 pdk/ 下的路徑 → pdk:pdk.sha256)
    manifest="${manifest:-MANIFEST.sha256}"; mbase="${manifest%%:*}"; [ "$mbase" = "$manifest" ] && mbase=.
    mf="${manifest#*:}"; [ "$mbase" != . ] && mf="../$mf"   # 清單檔在 repo 根;從 base-dir 看是 ../<manifest>
    ext_total=$((ext_total+1))
    d="vendor/external/$name"
    if [ ! -d "$d" ]; then
        echo "SKIP: external $name mirror 缺失(pin $url @ ${commit:0:9})— 消費組件不在建置閉包;網路機 tools/fetch-external.sh 後搬入"
        ext_skip=$((ext_skip+1))
        continue
    fi
    if [ -f "$d/.git" ] && [ ! -e "$d/${manifest#*:}" ] && ! git -C "$d" rev-parse HEAD >/dev/null 2>&1; then
        echo "SKIP: external $name submodule 未初始化(pin $url @ ${commit:0:9})— git submodule update --init $d"
        ext_skip=$((ext_skip+1))
        continue
    fi
    # 未初始化的 submodule(空目錄、或只有 .git 指標檔):必須 SKIP。不能用 rev-parse 失敗
    # 判 — `git -C <空目錄>` 會往上找到外層 repo,回傳的是工作樹自己的 HEAD,拿去比 pin
    # 必不等 → 報成「mirror ≠ pin,請更新 pin」的錯誤紅字(照做會把 pin 改壞)。
    # 判據 = 該目錄自己的 toplevel(無 tar 形態的 MANIFEST.sha256 時)
    if [ ! -f "$d/${manifest#*:}" ]; then
        top=$(git -C "$d" rev-parse --show-toplevel 2>/dev/null || true)
        if [ -z "$top" ] || [ "$(cd "$d" && pwd -P)" != "$(cd "$top" 2>/dev/null && pwd -P)" ]; then
            echo "SKIP: external $name submodule 未初始化(pin $url @ ${commit:0:9})— git submodule update --init $d"
            ext_skip=$((ext_skip+1))
            continue
        fi
    fi
    if command -v git >/dev/null 2>&1 && git -C "$d" rev-parse HEAD >/dev/null 2>&1; then
        cur=$(git -C "$d" rev-parse HEAD 2>/dev/null)
        if [ "$cur" != "$commit" ]; then
            echo "FAIL: external $name mirror @ ${cur:0:9} ≠ pin ${commit:0:9}(網路機跑 tools/fetch-external.sh 更新)"
            fails=1
            continue
        fi
    fi
    if [ -f "$d/${manifest#*:}" ]; then
        (cd "$d/$mbase" && shasum -a 256 -c --quiet "$mf" >/dev/null 2>&1) \
            || (cd "$d/$mbase" && shasum -a 256 -c "$mf" >/dev/null 2>&1) \
            || { echo "FAIL: external $name 的 ${manifest} 驗證失敗(base = $mbase)"; fails=1; continue; }
    fi
    ext_check=$((ext_check+1))
done < vendor/EXTERNAL.txt
if [ "$ext_check" -gt 0 ]; then
    echo "PASS: external pins(commit 對齊 + manifest)($ext_check/$ext_total 個 mirror 驗證)"
elif [ "$ext_skip" -gt 0 ]; then
    echo "SKIP: external pins 全數 mirror 缺失($ext_skip/$ext_total)— 建置不含 external 消費組件"
fi

exit $fails
