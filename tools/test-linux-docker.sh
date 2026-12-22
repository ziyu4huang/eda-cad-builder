#!/usr/bin/env bash
# tools/test-linux-docker.sh — 在 ubuntu 容器中驗證「離線機前置清單」足夠
# 階段一(有網路):安裝 docs/offline-rebuild.md 宣稱的前置 → commit 成映像
# 階段二(--network none):純離線跑 tools/build.sh(任何網路存取都會失敗)
#
# 環境變數:
#   WORKDIR=/host/path     測試樹 bind mount(跨 virtiofs,慢;且 OrbStack 共享目錄曾有
#                          檔案層損毀事故 — docs/pitfalls.md「Linux VM 驗證遇 header EBADF」)
#   WORKDIR=volume:<name>  測試樹放 named volume(容器 VM 內原生 ext4,快;推薦 —
#                          baseline.sh linux 預設此模式)
#   PHASES="..."           空白分隔子集,預設 "build verify regression audit"(判準全測);
#                          迭代時可 PHASES=build 只跑建置段
#   USE_CCACHE=1            掛 CCACHE_VOLUME(預設 eda-linux-ccache)於 /ccache,並把
#                           cc/c++/gcc/g++ masquerade 成 ccache(僅迭代驗證用;**判準全測
#                           不開**,乾淨建置語意不變)。映像自動換成衍生 oss-eda-ubuntu-ccache:1
#                           (首次從 staged 映像 apt ccache — 帶網路,屬階段一合法前置;
#                           staged 本體維持純離線機前置清單,不受影響)。
#                           ⚠️ 旗標不叫 CCACHE:泛用名 CCACHE 是 vendored configure 的
#                           env override(magic 實證:CC=「0 gcc」全炸)— docs/pitfalls.md
#   IMAGE                  階段一基礎映像(預設 ubuntu:24.04)
#   BUILD_START/BUILD_GROUP/BUILD_STAGE/BUILD_ONLY → build.sh 的 START/GROUP/STAGE/ONLY
set -e
cd "$(dirname "$0")/.."
# 標準環境(2026-12-14)= u22gcc13(ubuntu 22.04 + gcc-13,對齊公司落地機 Ubuntu 22 /
# glibc 2.35);LINUX_TARGET=u24 退回舊基準;自訂組合 = 同時明確給 IMAGE+STAGED
# (雷:只給 IMAGE 不給 STAGED 會撞既有 tag 跳過階段一、測錯基底 — docs/pitfalls.md)
LINUX_TARGET="${LINUX_TARGET:-u22gcc13}"
case "$LINUX_TARGET" in
    u22gcc13) IMAGE="${IMAGE:-ubuntu:22.04}"; STAGED="${STAGED:-oss-eda-ubuntu-prereq-u22gcc13:1}" ;;
    u24)      IMAGE="${IMAGE:-ubuntu:24.04}"; STAGED="${STAGED:-oss-eda-ubuntu-prereq:5}" ;;
    *)        IMAGE="${IMAGE:-}";             STAGED="${STAGED:-}" ;;
esac
[ -n "$IMAGE" ] && [ -n "$STAGED" ] \
    || { echo "ERROR:LINUX_TARGET=$LINUX_TARGET 需同時提供 IMAGE 與 STAGED" >&2; exit 1; }
# v3(Phase 3 fix):libbz2-dev 移除 — bzip2 已 vendored 靜態建置(builder/bzip2.sh),
# or-tools/openroad 解析到 _libs/bzip2,離線機不再需要任何系統庫標頭
# v4:apt cmake 移除 — cmake 已 vendored 自舉(builder/cmake.sh,host 編譯器
# bootstrap;openroad 上游 CMP0144 需 cmake ≥ 3.27,host 版本不可控)
# v5:補 gawk — yosys memories suite 需要它(ubuntu 預設只有 mawk,上輪 SKIP)
# v6(2026-12-14):標準環境 = ubuntu:22.04 + gcc-13(toolchain PPA;glibc 2.35 對齊公司
# 落地機)— 映像配方與三雷見 .agents/skills/eda-linux-docker/;STAGED 由上方 LINUX_TARGET
# case 給定,此處不再預設(gcc-11 實證:jammy 預設編譯器建不動 xls,見同 skill)
# ccache 衍生映像(僅 CCACHE=1 時用;與 staged 分家,離線前置驗證語意不被稀釋)
CCACHE_IMAGE="oss-eda-ubuntu-ccache:1"
CCACHE_VOLUME="${CCACHE_VOLUME:-eda-linux-ccache}"
USE_CCACHE="${CCACHE:-0}"
PHASES="${PHASES:-build proven verify regression audit}"
# 掛載的工作樹(預設 repo 本體;測 Linux 時請指向 git archive 解壓的獨立副本,
# 避免容器把 Linux ELF 裝進與 macOS 共用的 _toolchain)
WORKDIR="${WORKDIR:-$(pwd)}"
CID="oss-eda-prereq-tmp"

phase_selected() { # <name> — PHASES 空白分隔子集判定
    case " $PHASES " in *" $1 "*) return 0 ;; *) return 1 ;; esac
}

if ! docker image inspect "$STAGED" >/dev/null 2>&1; then
    echo "== 階段一:準備前置映像($IMAGE → $STAGED)=="
    docker rm -f "$CID" >/dev/null 2>&1 || true
    docker run -d --platform linux/arm64 --name "$CID" "$IMAGE" sleep infinity >/dev/null
    docker exec "$CID" bash -c '
        export DEBIAN_FRONTEND=noninteractive
        apt-get update -qq
        apt-get install -y -qq --no-install-recommends \
            build-essential perl xz-utils ca-certificates gawk >/dev/null
        echo "前置工具:"; for t in cc c++ make perl tar xz gawk; do command -v "$t"; done
        echo "python3(刻意不裝,套件自建 CPython):"
        command -v python3 || echo "  python3 不存在 ✓"
        echo "libbz2-dev(刻意不裝,bzip2 已 vendored):"
        [ ! -f /usr/include/bzlib.h ] && echo "  bzlib.h 不存在 ✓"
        echo "cmake(刻意不裝,vendored 自舉 builder/cmake.sh):"
        command -v cmake || echo "  cmake 不存在 ✓"
    '
    docker commit "$CID" "$STAGED" >/dev/null
    docker rm -f "$CID" >/dev/null
fi

RUN_IMAGE="$STAGED"
if [ "$USE_CCACHE" = "1" ]; then
    if ! docker image inspect "$CCACHE_IMAGE" >/dev/null 2>&1; then
        echo "== 階段一b:派生 ccache 映像($STAGED → $CCACHE_IMAGE;迭代加速用)=="
        docker rm -f "$CID" >/dev/null 2>&1 || true
        docker run -d --platform linux/arm64 --name "$CID" "$STAGED" sleep infinity >/dev/null
        docker exec "$CID" bash -c '
            export DEBIAN_FRONTEND=noninteractive
            apt-get update -qq
            apt-get install -y -qq --no-install-recommends ccache >/dev/null
            echo "ccache $(ccache --version | head -1) 已裝"
        '
        docker commit "$CID" "$CCACHE_IMAGE" >/dev/null
        docker rm -f "$CID" >/dev/null
    fi
    RUN_IMAGE="$CCACHE_IMAGE"
fi

# 測試樹掛載:host path = bind mount;volume:<name> = named volume(ext4)
MOUNT_ARGS=()
case "$WORKDIR" in
    volume:*) MOUNT_ARGS=(-v "${WORKDIR#volume:}:/work") ;;
    *)        MOUNT_ARGS=(-v "$WORKDIR:/work") ;;
esac
CCACHE_ARGS=()
if [ "$USE_CCACHE" = "1" ]; then
    CCACHE_ARGS=(-v "$CCACHE_VOLUME:/ccache" -e CCACHE_DIR=/ccache)
fi

echo "== 階段二:斷網離線(workdir=$WORKDIR phases=\"$PHASES\" image=$RUN_IMAGE)=="
docker run --rm \
    -w /work \
    "${MOUNT_ARGS[@]}" \
    ${CCACHE_ARGS[@]+"${CCACHE_ARGS[@]}"} \
    ${BUILD_START:+-e START="$BUILD_START"} \
    ${BUILD_GROUP:+-e GROUP="$BUILD_GROUP"} \
    ${BUILD_STAGE:+-e STAGE="$BUILD_STAGE"} \
    ${BUILD_ONLY:+-e ONLY="$BUILD_ONLY"} \
    ${BUILD_NPROC:+-e NPROC="$BUILD_NPROC"} \
    -e "PHASES=$PHASES" \
    -e "USE_CCACHE=$USE_CCACHE" \
    ${VERIFY_GATE_LOG:+-e VERIFY_GATE_LOG="$VERIFY_GATE_LOG"} \
    ${VERIFY_GATES:+-e VERIFY_GATES="$VERIFY_GATES"} \
    -e "REGRESSION_GIT_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo n/a)" \
    -e "REGRESSION_HARDWARE=$( (sysctl -n machdep.cpu.brand_string 2>/dev/null \
        || grep -m1 "model name" /proc/cpuinfo 2>/dev/null | cut -d: -f2 \
        || echo n/a) | sed 's/^ *//' ) (docker host)" \
    --network none \
    "$RUN_IMAGE" bash -c '
set -e
echo "== 前置檢查(離線)=="
for t in cc c++ make perl bash tar xz; do
    command -v "$t" >/dev/null || { echo "MISSING: $t"; exit 3; }
done
if command -v python3 >/dev/null 2>&1; then
    echo "python3 不應存在(套件自建 CPython)"; exit 3
fi
if command -v cmake >/dev/null 2>&1; then
    echo "cmake 不應存在(套件自舉 vendored cmake)"; exit 3
fi
phase_selected() { case " $PHASES " in *" $1 "*) return 0 ;; *) return 1 ;; esac; }
# 旗標名用 USE_CCACHE 而非 CCACHE:泛用名 CCACHE 是 vendored configure 的慣用
# env override(magic:AC_CHECK_PROG(CCACHE,…) 會優先吃環境 CCACHE → CC="0 gcc")
if [ "${USE_CCACHE:-0}" = "1" ]; then
    command -v ccache >/dev/null 2>&1 \
        || { echo "CCACHE=1 但映像沒有 ccache(需先派生 oss-eda-ubuntu-ccache:1)"; exit 3; }
    mkdir -p /ccache-bin
    for t in cc c++ gcc g++; do ln -sf "$(command -v ccache)" "/ccache-bin/$t"; done
    export PATH="/ccache-bin:$PATH"
    ccache -M 30G >/dev/null
    echo "== ccache 啟用(masquerade /ccache-bin;統計見結尾)=="
fi
if phase_selected build; then tools/build.sh; fi
if phase_selected proven; then tools/proven.sh --sample "${PROVEN_SAMPLE:-1}"; fi   # L1 儀器層:紅則不跑下層
if phase_selected verify; then tools/verify.sh; fi
if phase_selected regression; then tools/regression.sh; fi
if phase_selected audit; then tools/audit-offline.sh; fi
if [ "${USE_CCACHE:-0}" = "1" ]; then ccache -s | head -12; fi
'
