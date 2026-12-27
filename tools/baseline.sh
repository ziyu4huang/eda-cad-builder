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
#                              BUILD_START=<comp> 可續建;CCACHE=1 迭代加速(判準全測勿開)。
#                              標準環境 = ubuntu 22.04 + gcc-13(LINUX_TARGET 預設
#                              u22gcc13,對齊公司落地機;映像 prereq-u22gcc13:1、樹
#                              volume eda-linux-u22gcc13 暖用,REBUILD_IMAGE=1 從頭重建
#                              映像;LINUX_TARGET=u24 退回 24.04 舊基準)。
#                              git archive HEAD 串流進容器解包;標準樹保留、ad-hoc
#                              volume 全綠後自動清(KEEP_LINUX_TREE=1/0 明示)。
#                              BASELINE_LINUX_TREE=<path> 覆寫為 bind 模式。
#                              LINUX_SRC_REF=WORKTREE 同步「HEAD + 工作樹變更」(暫存 index 快照
#                              tree,不動 branch/index;要驗未 commit 的 in-flight 工作時用 —
#                              預設 HEAD 會把 volume 內未 commit 檔案覆蓋回 commit 版 = 測錯樹)。
#                              submodule mirror(vendor/external/*)由 tools/tree-snapshot.sh
#                              seed-volume 補齊(git archive 只帶 gitlink)+ 消費端 AppleDouble 驗證。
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

    # [0/3] L1 proven(儀器自測 + 正控 / 負控抽樣;docs/self-improve-plan-v2.md §2):儀器本身
    # 量不到時,audit / verify / regression 的數字不可信 → 紅則 exit 4 不跑三件套。
    # PROVEN=0 跳過;PROVEN_SAMPLE=N 抽樣題數(預設 1)。
    if [ "${PROVEN:-1}" != "0" ]; then
        echo "== [0/3] proven(L1:儀器自測 + 正控 / 負控抽樣)=="
        if ! tools/proven.sh --sample "${PROVEN_SAMPLE:-1}" > "$WORK/proven.out" 2>&1; then
            sed $'s/\033\\[[0-9;]*m//g' "$WORK/proven.out" | grep -E 'FAIL|NOTRUN|summary' | head -20
            echo "VERDICT: L1 RED — 儀器本身量不到(proven 紅),不跑 audit / verify / regression;詳 $WORK/proven.out"
            exit 4
        fi
        grep -E '^== proven summary' "$WORK/proven.out"
    fi

    echo "== [1/3] audit-offline =="
    tools/audit-offline.sh > "$WORK/audit.log" 2>&1 || audit_rc=$?
    tail -5 "$WORK/audit.log"

    echo "== [2/3] verify =="
    tools/verify.sh > "$WORK/verify.out" 2>&1 || verify_rc=$?
    grep '^== summary' "$WORK/verify.out" || tail -10 "$WORK/verify.out"

    echo "== [3/3] regression(重生 docs/regression-baseline-$ARCH.md;強制全量)=="
    # stderr 穿透到本 script 的 stderr(主 log 的 suite-progress 進度行;tools/regression.sh progress()),
    # 同時仍併入 regression.out — 判準只看 SUMMARY / doc,不受影響(iteration2-plan A3)
    SUITES= tools/regression.sh > "$WORK/regression.out" 2> >(tee -a "$WORK/regression.out" >&2) || regression_rc=$?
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
    # 標準測試環境(2026-12-14 使用者指示)= ubuntu 22.04 + gcc-13:對齊公司落地機
    # 約束(Ubuntu 22 / glibc 2.35),映像 oss-eda-ubuntu-prereq-u22gcc13:1。
    # 從頭重建路徑:bash .agents/skills/eda-linux-docker/make-u22gcc13-image.sh --force
    # (或 REBUILD_IMAGE=1;動線與雷點見 .agents/skills/eda-linux-docker/SKILL.md)。
    # LINUX_TARGET=u24 退回 ubuntu 24.04 舊基準(oss-eda-ubuntu-prereq:5,gcc 13.3)。
    local target="${LINUX_TARGET:-u22gcc13}"
    local image staged std_vol
    case "$target" in
        u22gcc13) image=ubuntu:22.04; staged=oss-eda-ubuntu-prereq-u22gcc13:1; std_vol=eda-linux-u22gcc13 ;;
        u24)      image=ubuntu:24.04; staged=oss-eda-ubuntu-prereq:5;          std_vol=eda-linux-u24 ;;
        *) die "未知 LINUX_TARGET=$target(u22gcc13|u24;自訂組合請直接驅動 test-linux-docker.sh)" ;;
    esac
    # 測試樹:預設 named volume(容器 VM 內原生 ext4;bind mount 跨 virtiofs 慢,
    # 且 OrbStack 共享目錄曾有檔案層損毀 — docs/pitfalls.md「Linux VM 驗證遇 header
    # EBADF」)。BASELINE_LINUX_TREE 給定時退回 bind 模式(macOS 側要直接翻樹時用)。
    local vol="${BASELINE_LINUX_VOLUME:-$std_vol}"
    local tree="${BASELINE_LINUX_TREE:-}"
    # LINUX_SRC_REF:同步來源 ref(預設 HEAD = 驗當前工作樹;可指 origin/main 驗已推主線)
    local src_ref="${LINUX_SRC_REF:-HEAD}"
    local host_arch workdir_spec doc_rel="docs/regression-baseline-linux-arm64.md" src dst
    # WORKTREE:HEAD + 工作樹變更 → 暫存 index 快照 tree(不動 branch/HEAD/index/stash)。
    # 2026-12-21 教訓:預設 HEAD 同步會把 volume 內未 commit 的 in-flight 檔案悄悄覆蓋回
    # commit 版 — 測的是錯的樹卻全綠。doc git 欄帶括號註記(report 會剝掉括號後可再生效)。
    local wt_note=""
    if [ "$src_ref" = "WORKTREE" ]; then
        src_ref="$(tools/tree-snapshot.sh tree)"
        wt_note="(HEAD+worktree +wt:${src_ref:0:9})"
    fi
    host_arch="$(git rev-parse --short HEAD 2>/dev/null || echo n/a)$wt_note"
    dst="$DOCS_DIR/regression-baseline-linux-arm64.md"

    if [ -n "${REBUILD_IMAGE:-}" ]; then
        echo "== REBUILD_IMAGE=1:刪除 $staged,階段一將從 base 從頭重建 =="
        docker rmi -f "$staged" >/dev/null
    fi

    if [ -n "$tree" ]; then
        mkdir -p "$tree"
        echo "== 同步測試樹(bind:$tree;git archive $src_ref,保留 _builds/output 供續建)=="
        git archive "$src_ref" | tar -x -C "$tree"
        workdir_spec="$tree"
    else
        echo "== 同步測試樹進 docker volume:$vol(git archive $src_ref 串流進容器解包;保留 _builds/output 供續建)=="
        tools/tree-snapshot.sh seed-volume "$vol" "$image" "$src_ref"
        tools/tree-snapshot.sh verify-volume "$vol" "$image"
        workdir_spec="volume:$vol"
    fi

    echo "== 驅動 tools/test-linux-docker.sh(斷網全測:build → verify → regression → audit)=="
    echo "(target=$target image=$staged;長跑,建議 tmux)"
    IMAGE="$image" STAGED="$staged" USE_CCACHE="${USE_CCACHE:-}" BUILD_START="${BUILD_START:-}" \
        WORKDIR="$workdir_spec" tools/test-linux-docker.sh

    echo "== 搬回 linux baseline doc(補 git sha=$host_arch)=="
    if [ -n "$tree" ]; then
        src="$tree/$doc_rel"
        [ -f "$src" ] || die "容器樹內沒有產出 $src — 檢查容器 log"
    else
        src="$WORK/linux-arm64.md"
        docker run --rm -v "$vol:/work" "$image" cat "/work/$doc_rel" > "$src" \
            || die "volume $vol 內沒有產出 $doc_rel — 檢查容器 log"
    fi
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
    # 磁碟治理:標準環境 volume 保留暖用(2026-12-14 指示「不每次從頭重建」;ccache
    # volume 同樣保留,未變組件重建多為 cache hit)。非標準/ad-hoc volume
    # (BASELINE_LINUX_VOLUME 指向別名)GREEN 後自動清,只留報告 — RED 走不到這
    # (上方任一 exit 1 / test-linux-docker.sh 非零時 set -e 先中斷)→ 樹保留供診斷。
    # KEEP_LINUX_TREE=1 一律保留;=0 一律清(含標準);bind 模式不清(使用者自選路徑)。
    if [ -z "$tree" ] && [ "${KEEP_LINUX_TREE:-auto}" != "1" ]; then
        if [ "$vol" != "$std_vol" ] || [ "${KEEP_LINUX_TREE:-auto}" = "0" ]; then
            { docker volume rm "$vol" >/dev/null \
                && echo "== 已清理測試樹 volume:$vol(只留報告:docs/ doc + 驅動端 log)=="; } \
                || echo "警告:volume $vol 清理失敗(可手動 docker volume rm)"
        else
            echo "== 標準環境 volume:$vol 保留暖用(KEEP_LINUX_TREE=0 可清)=="
        fi
    fi
    echo "VERDICT: GREEN(容器內 audit/verify/regression 任一失敗時 test-linux-docker.sh 已先行中斷)"
}

cmd_linux_audit() { # linux-audit — 快速容器煙囪(≈ 5 分):同步 → 消費端驗證 → 容器內 audit-only
    # iteration2-plan A2(L0099):新 / 改的 audit 檢查或產生器只在 host 綠就 commit,第一次進容器才紅
    # (2026-12-27:coverage-gen 的 awk 走訪順序、submodule-lint 假設有 git),代價是 50 分鐘的 baseline 重跑。
    # 本模式不 build / verify / regression、不搬 doc;判準 = 容器內 tools/audit-offline.sh 的 rc。
    command -v docker >/dev/null 2>&1 || die "需要 docker"
    local target="${LINUX_TARGET:-u22gcc13}" image staged std_vol
    case "$target" in
        u22gcc13) image=ubuntu:22.04; staged=oss-eda-ubuntu-prereq-u22gcc13:1; std_vol=eda-linux-u22gcc13 ;;
        u24)      image=ubuntu:24.04; staged=oss-eda-ubuntu-prereq:5;          std_vol=eda-linux-u24 ;;
        *) die "未知 LINUX_TARGET=$target(u22gcc13|u24)" ;;
    esac
    local vol="${BASELINE_LINUX_VOLUME:-$std_vol}" src_ref="${LINUX_SRC_REF:-HEAD}"
    [ "$src_ref" = WORKTREE ] && src_ref="$(tools/tree-snapshot.sh tree)"
    echo "== linux-audit:同步 $src_ref 進 docker volume:$vol(git archive 串流進容器解包)=="
    tools/tree-snapshot.sh seed-volume "$vol" "$image" "$src_ref"
    tools/tree-snapshot.sh verify-volume "$vol" "$image"
    echo "== 容器內 audit-only(PHASES=audit;--network none)=="
    IMAGE="$image" STAGED="$staged" PHASES=audit WORKDIR="volume:$vol" tools/test-linux-docker.sh
    echo "VERDICT: GREEN(容器內 audit 通過;這不是完整 baseline — build / verify / regression 未跑)"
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
    linux-audit) cmd_linux_audit ;;
    report) cmd_report ;;
    proven) shift; tools/proven.sh "$@" ;;
    *) die "用法: tools/baseline.sh [local|linux|linux-audit|report|proven [--sample N|--full|--only …|--selftest]]" ;;
esac
