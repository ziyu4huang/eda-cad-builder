#!/usr/bin/env bash
# tools/skip-marker-selftest.sh — 「已建即跳過」marker(builder/common.sh component_fingerprint /
# run_component;docs/self-improve-plan-v2.md SDL4)的正控 / 負控 / 守衛對照。
#
#   tools/skip-marker-selftest.sh        # 需先有 output/stage(全量、marker 齊);~20 秒
#
# 每個控制都先斷言「壞例 / 契例真的存在」再跑(2026-12-23 L0061:依賴鏈負控挑了 deps=- 的 readline,
# cp 失敗、壞例根本沒建出來,「負控」看起來通過 — 其實是別的規則在動)。判定一律「輸出寫檔 → 對檔案 grep」
# (鐵則 5)。相容性:bash 3.2。
set -euo pipefail
cd "$(dirname "$0")/.." || exit 2
source builder/common.sh
M="$STAGE_ROOT/share/eda/components.d"
W="$BUILDS_ROOT/skip-marker-selftest"; rm -rf "$W"; mkdir -p "$W"
pass=0; fail=0
ok()   { pass=$((pass+1)); printf '\033[32mPASS\033[0m %s\n' "$*"; }
bad()  { fail=$((fail+1)); printf '\033[31mFAIL\033[0m %s\n' "$*"; }
strip() { sed $'s/\033\\[[0-9;]*m//g' "$1" > "$1.txt"; }   # build.sh 的 step() 帶 ANSI 色;比對一律對去色副本
must() { # must <desc> <file> <ERE>:檔案(去色)必含 ERE
    strip "$2"; if grep -qE -- "$3" "$2.txt"; then ok "$1"; else bad "$1(見 $2)"; fi
}
mustnot() { # mustnot <desc> <file> <ERE>:檔案(去色)必不含 ERE
    strip "$2"; if grep -qE -- "$3" "$2.txt"; then bad "$1(見 $2)"; else ok "$1"; fi
}
dep_csv() { awk -F'\t' -v n="$1" '!/^#/ && $1==n {print $5; exit}' "$REPO_ROOT/builder/components.tsv"; }

# ---- 契例 / 壞例存在性斷言(L0061 的教訓:控制前先確認對象是真的)---------------------------
CHEAP=bzip2; DEP_COMP=klayout
[ -f "$REPO_ROOT/builder/$CHEAP.sh" ] || { echo "缺 builder/$CHEAP.sh" >&2; exit 2; }
[ -f "$M/$CHEAP" ] && [ -f "$M/$DEP_COMP" ] || { echo "缺 marker(stage 不是 marker 齊的全量樹;先 tools/build.sh --bless)" >&2; exit 2; }
DEP="$(dep_csv "$DEP_COMP")"; DEP="${DEP%%,*}"
[ -n "$DEP" ] && [ "$DEP" != "-" ] && [ -f "$M/$DEP" ] || { echo "契例不存在:$DEP_COMP 的第一個 dep($DEP)非空且已有 marker — 換一個有 dep 的組件" >&2; exit 2; }
echo "fixtures: cheap=$CHEAP  dependent=$DEP_COMP → dep=$DEP"

# ---- 1. 建置路徑(FORCE)→ 必「完成」且 marker 重寫 --------------------------------
FORCE=1 ONLY="$CHEAP" tools/build.sh > "$W/1.log" 2>&1 || { bad "FORCE ONLY=$CHEAP 建置 rc≠0(見 $W/1.log)"; }
must "FORCE=1 ONLY=$CHEAP → 重編(完成)" "$W/1.log" "^ -> $CHEAP 完成 \("
# ---- 2. 指紋相同 → 必 [skip] ----------------------------------------------------------
ONLY="$CHEAP" tools/build.sh > "$W/2.log" 2>&1 || bad "暖 ONLY=$CHEAP rc≠0(見 $W/2.log)"
must "指紋相同 → [skip]" "$W/2.log" "^ -> \[skip\] $CHEAP"
# ---- 3. 改 builder 一行 → 必重編(負控:指紋含 builder 腳本雜湊)----------------------
printf '\n# skip-marker-selfctl %s\n' "$(date +%s)" >> "$REPO_ROOT/builder/$CHEAP.sh"
trap 'git checkout -- "$REPO_ROOT/builder/$CHEAP.sh" 2>/dev/null || true' EXIT
ONLY="$CHEAP" tools/build.sh > "$W/3.log" 2>&1 || bad "改 builder 後 ONLY=$CHEAP rc≠0(見 $W/3.log)"
must "builder 改一行 → 重編(完成)" "$W/3.log" "^ -> $CHEAP 完成 \("
git checkout -- "$REPO_ROOT/builder/$CHEAP.sh"; trap - EXIT
# ---- 3b. builder 還原 → 指紋又變 → 必再重編(marker 回到乾淨腳本的指紋;暖跑才會全 skip)------
ONLY="$CHEAP" tools/build.sh > "$W/3b.log" 2>&1 || bad "builder 還原後 ONLY=$CHEAP rc≠0(見 $W/3b.log)"
must "builder 還原 → 再重編(完成)" "$W/3b.log" "^ -> $CHEAP 完成 \\("
# ---- 4. 依賴鏈:弄髒 dep 的 marker → 依賴者必重編;還原後再重編(dep 再變);第三次 skip ----
cp "$M/$DEP" "$W/dep.marker.bak"; printf 'X\n' >> "$M/$DEP"
ONLY="$DEP_COMP" tools/build.sh > "$W/4a.log" 2>&1 || bad "弄髒 $DEP marker 後 ONLY=$DEP_COMP rc≠0(見 $W/4a.log)"
must "dep marker 弄髒 → 依賴者 $DEP_COMP 重編" "$W/4a.log" "^ -> $DEP_COMP 完成 \("
cp "$W/dep.marker.bak" "$M/$DEP"
ONLY="$DEP_COMP" tools/build.sh > "$W/4b.log" 2>&1 || bad "還原 $DEP marker 後 ONLY=$DEP_COMP rc≠0(見 $W/4b.log)"
must "dep marker 還原 → 依賴者再重編(dep 指紋又變)" "$W/4b.log" "^ -> $DEP_COMP 完成 \("
ONLY="$DEP_COMP" tools/build.sh > "$W/4c.log" 2>&1 || bad "第三次 ONLY=$DEP_COMP rc≠0(見 $W/4c.log)"
must "第三次 → [skip]" "$W/4c.log" "^ -> \[skip\] $DEP_COMP"
# ---- 5. 冷建守衛(L0063):marker 不全 + 非 ONLY + 非啟動器 → 必拒;補回 → 暖跑全 skip -----------
mv "$M/$CHEAP" "$W/$CHEAP.marker.bak"
if tools/build.sh > "$W/5a.log" 2>&1; then bad "marker 不全的裸 tools/build.sh 應拒卻跑掉了(見 $W/5a.log)"; else ok "marker 不全的裸 tools/build.sh → 拒(rc≠0)"; fi
must "守衛訊息指向 eda-run.sh" "$W/5a.log" "冷建.*tools/eda-run.sh"
mv "$W/$CHEAP.marker.bak" "$M/$CHEAP"
tools/build.sh > "$W/5b.log" 2>&1 || bad "暖全量 rc≠0(見 $W/5b.log)"
strip "$W/5b.log"; n_skip="$(grep -c '\[skip\]' "$W/5b.log.txt" || true)"
if [ "$n_skip" -eq "$(awk -F'\t' '!/^#/ && $1 != "" {n++} END{print n+0}' "$REPO_ROOT/builder/components.tsv")" ]; then ok "暖全量 → 全部 [skip]($n_skip)"; else bad "暖全量 skip 數 $n_skip ≠ 組件數(見 $W/5b.log)"; fi

echo "skip-marker selftest: $pass pass, $fail fail(明細 $W/)"
[ "$fail" -eq 0 ]
