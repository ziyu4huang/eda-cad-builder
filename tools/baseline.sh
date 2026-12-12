#!/usr/bin/env bash
# tools/baseline.sh — 統一 baseline workflow 入口
#
# 把驗收三件套(audit-offline / verify / regression)與 baseline 文件重生收斂成一個
# 指令,並對 commit 版 baseline 做逐 suite diff(新增/消失/PASS↔FAIL 翻轉一眼可見)。
#
# 用法:
#   tools/baseline.sh local    audit → verify → regression,重生本平台 baseline doc
#   tools/baseline.sh linux    驅動 tools/test-linux-docker.sh(斷網全測),完成後把
#                              linux baseline doc 搬回 docs/(自動補 git sha)。
#                              BUILD_START=<comp> 可續建;測試樹預設 /tmp/eda-linux-test
#                              (BASELINE_LINUX_TREE 可覆寫),git archive HEAD 同步。
#   tools/baseline.sh report   只讀:兩平台 baseline doc 現況 + 過時偵測
#                              (doc 記的 git 是否 HEAD 祖先)
#
# 退出碼:0 = 全綠且無 suite 退步;非零 = 有 FAIL 或 suite 狀態翻壞(CI 可直接用)。
set -e
cd "$(dirname "$0")/.."
source builder/common.sh

DOCS_DIR="$REPO_ROOT/docs"
WORK="$BUILDS_ROOT/baseline-work"
mkdir -p "$WORK"

# suite 狀態行 → "STATUS suite" 正規化(PASS/FAIL 有時間欄、SKIP 沒有;名稱截到 `(` 前)
normalize_suite_lines() { # <file>
    awk '$1 == "PASS" || $1 == "FAIL" || $1 == "SKIP" {
           status=$1; if (status=="SKIP") name=$2; else name=$3;
           sub(/\(.*/, "", name); print status, name }' "$1"
}

# 舊(commit 版)vs 新(本次)baseline 的逐 suite diff
baseline_diff() { # <arch>
    local arch="$1"
    local old="$WORK/old-$arch.txt" news="$WORK/new-$arch.txt"
    git show "HEAD:docs/regression-baseline-$arch.md" > "$WORK/old-doc-$arch.md" 2>/dev/null \
        || : > "$WORK/old-doc-$arch.md"
    normalize_suite_lines "$WORK/old-doc-$arch.md" | sort > "$old"
    normalize_suite_lines "$DOCS_DIR/regression-baseline-$arch.md" | sort > "$news"

    local added removed changed
    added=$(comm -13 "$old" "$news" | grep '^PASS\|^FAIL' || true)
    removed=$(comm -23 "$old" "$news" | grep '^PASS\|^FAIL' || true)
    # changed 欄位:suite 舊狀態 新狀態(join -o 0,1.1,2.1 → "suite OLD NEW";
    # join 欄位=第 2 欄(suite),輸入須按 join 欄排序)
    changed=$(LC_ALL=C join -j2 -o 0,1.1,2.1 \
        <(LC_ALL=C sort -k2,2 "$old") \
        <(LC_ALL=C sort -k2,2 "$news") \
        | awk '$2 != $3')

    if [ -n "$added" ]; then
        echo "  新增 suite:"
        echo "$added" | sed 's/^/    + /'
    fi
    if [ -n "$removed" ]; then
        echo "  消失 suite:"
        echo "$removed" | sed 's/^/    - /'
    fi
    if [ -n "$changed" ]; then
        echo "  狀態翻轉(suite 舊→新):"
        echo "$changed" | sed 's/^/    ! /'
    fi
    [ -z "$added" ] && [ -z "$removed" ] && [ -z "$changed" ] && echo "  與 commit 版無 suite 集合/狀態變化" || true

    # 翻壞偵測:任何 suite 從 PASS 變 FAIL/SKIP → 回傳 1
    [ -z "$(echo "$changed" | awk '$2=="PASS"')" ]
}

print_result_line() { # <arch> <doc>
    local arch="$1" doc="$2"
    local result
    result=$(grep -m1 '^## 結果' "$doc" || echo '## 結果: (無)')
    printf '[%s] %s\n' "$arch" "$result"
}

cmd_local() {
    local verify_rc=0 regression_rc=0 audit_rc=0
    [ -x "$STAGE_ROOT/bin/yosys" ] || die "output/stage 沒有建置 — 先跑 tools/build.sh(START=<comp> 可續建)"
    # sparse checkout 樹:baseline_diff 的 git show、regression 的 vendor 測試樹都會
    # 觸發 lazy fetch(缺 blob 時向 promisor 要物件)— 離線必炸 → 擋在前面
    if [ "$(git config --bool core.sparseCheckout 2>/dev/null || echo false)" = "true" ]; then
        die "sparse checkout 樹不能跑 baseline local(缺 blob 觸發 lazy fetch;regression 需全量 vendor 測試樹)— 全量 hydrate 後再跑(git sparse-checkout disable)"
    fi
    # baseline local = 全量驗收:stage 必須是全量(P2 選擇性建置的部分 stage 在此擋下);
    # regression 強制 SUITES=(清掉使用者 export 的過濾,防靜默只跑一部分)
    local MARKER="$STAGE_ROOT/share/eda/components" total
    if [ -f "$MARKER" ]; then
        total=$(grep -vc '^#\|^$' "$REPO_ROOT/builder/components.tsv")
        [ "$(grep -c . "$MARKER")" -eq "$total" ] \
            || die "baseline local 是全量驗收,目前 stage 是部分建置($(grep -c . "$MARKER")/$total)— 全量建置後再跑"
    fi

    echo "== [1/3] audit-offline =="
    tools/audit-offline.sh > "$WORK/audit.log" 2>&1 || audit_rc=$?
    tail -5 "$WORK/audit.log"

    echo "== [2/3] verify =="
    tools/verify.sh > "$WORK/verify.out" 2>&1 || verify_rc=$?
    grep '^== summary' "$WORK/verify.out" || tail -10 "$WORK/verify.out"

    echo "== [3/3] regression(重生 docs/regression-baseline-$ARCH.md;強制全量)=="
    SUITES= tools/regression.sh > "$WORK/regression.out" 2>&1 || regression_rc=$?
    grep '^總計' "$WORK/regression.out" || tail -10 "$WORK/regression.out"

    echo
    echo "== baseline diff(vs commit 版)=="
    local_diff_ok=1
    baseline_diff "$ARCH" || local_diff_ok=0

    echo
    print_result_line "$ARCH" "$DOCS_DIR/regression-baseline-$ARCH.md"
    echo "詳細 log:_builds/baseline-work/{audit.log,verify.out,regression.out}"

    if [ "$audit_rc" -ne 0 ] || [ "$verify_rc" -ne 0 ] || [ "$regression_rc" -ne 0 ]; then
        echo "VERDICT: RED(audit=$audit_rc verify=$verify_rc regression=$regression_rc)"
        exit 1
    fi
    if [ "$local_diff_ok" -ne 1 ]; then
        echo "VERDICT: RED(audit/verify/regression 全綠,但有 suite 相對 commit 版翻壞 — 見上方 diff)"
        exit 1
    fi
    echo "VERDICT: GREEN"
}

cmd_linux() {
    command -v docker >/dev/null 2>&1 || die "需要 docker"
    local tree="${BASELINE_LINUX_TREE:-/tmp/eda-linux-test}"
    local host_arch
    host_arch=$(git rev-parse --short HEAD 2>/dev/null || echo n/a)

    mkdir -p "$tree"
    echo "== 同步測試樹(git archive HEAD → $tree;保留 _builds/output 供續建)=="
    git archive HEAD | tar -x -C "$tree"

    echo "== 驅動 tools/test-linux-docker.sh(斷網全測:build → verify → regression → audit)=="
    echo "(長跑;建議用 run_in_background 執行本模式)"
    BUILD_START="${BUILD_START:-}" WORKDIR="$tree" tools/test-linux-docker.sh

    echo "== 搬回 linux baseline doc(補 git sha=$host_arch)=="
    local src="$tree/docs/regression-baseline-linux-arm64.md" dst="$DOCS_DIR/regression-baseline-linux-arm64.md"
    [ -f "$src" ] || die "容器樹內沒有產出 $src — 檢查容器 log"
    # 容器樹無 .git → doc 的 git 欄是 n/a;測試樹剛以 git archive HEAD 同步,回填 host sha 為真
    sed "s/^- git: n\/a\$/- git: $host_arch/" "$src" > "$dst"

    echo
    echo "== baseline diff(vs commit 版)=="
    local_diff_ok=1
    baseline_diff linux-arm64 || local_diff_ok=0

    echo
    print_result_line "linux-arm64" "$dst"
    if [ "$local_diff_ok" -ne 1 ]; then
        echo "VERDICT: RED(linux suite 相對 commit 版翻壞 — 見上方 diff)"
        exit 1
    fi
    echo "VERDICT: GREEN(容器內 audit/verify/regression 任一失敗時 test-linux-docker.sh 已先行中斷)"
}

cmd_report() {
    local f arch gitsha since verdict
    printf '%-14s %-11s %-24s %-8s %s\n' "平台" "doc git" "結果" "新鮮度" "日期"
    for f in "$DOCS_DIR"/regression-baseline-*.md; do
        arch=$(basename "$f" | sed 's/regression-baseline-//; s/\.md$//')
        # sha 後可能帶括號註記(如「5908120ec(archive 樹無 .git → host 端 backfill)」)→ 剝掉
        gitsha=$(grep -m1 '^- git:' "$f" | awk '{print $3}' | cut -d'(' -f1)
        local result date_s
        result=$(grep -m1 '^## 結果' "$f" | sed 's/^## 結果: //')
        date_s=$(grep -m1 '^- 日期:' "$f" | awk '{print $3}')
        if [ "$gitsha" = "n/a" ] || [ -z "$gitsha" ]; then
            verdict="無法定位 commit"
        elif git merge-base --is-ancestor "$gitsha" HEAD 2>/dev/null; then
            since=$(git rev-list --count "$gitsha..HEAD")
            if [ "$since" -eq 0 ]; then verdict="fresh"; else verdict="過時(+${since} commits)"; fi
        else
            verdict="doc git 非 HEAD 祖先(分線?)"
        fi
        printf '%-14s %-11s %-24s %-8s %s\n' "$arch" "$gitsha" "$result" "$verdict" "$date_s"
    done
    echo
    echo "重生:tools/baseline.sh local / linux(用法見檔頭註解)"
}

case "${1:-local}" in
    local)  cmd_local ;;
    linux)  cmd_linux ;;
    report) cmd_report ;;
    *) die "用法: tools/baseline.sh [local|linux|report]" ;;
esac
