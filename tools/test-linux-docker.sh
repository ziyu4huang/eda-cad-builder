#!/usr/bin/env bash
# tools/test-linux-docker.sh — 在 ubuntu 容器中驗證「離線機前置清單」足夠
# 階段一(有網路):安裝 docs/offline-rebuild.md 宣稱的前置 → commit 成映像
# 階段二(--network none):純離線跑 tools/build.sh(任何網路存取都會失敗)
set -e
cd "$(dirname "$0")/.."
IMAGE="${IMAGE:-ubuntu:24.04}"
# v3(Phase 3 fix):libbz2-dev 移除 — bzip2 已 vendored 靜態建置(builder/bzip2.sh),
# or-tools/openroad 解析到 _libs/bzip2,離線機不再需要任何系統庫標頭
# v4:apt cmake 移除 — cmake 已 vendored 自舉(builder/cmake.sh,host 編譯器
# bootstrap;openroad 上游 CMP0144 需 cmake ≥ 3.27,host 版本不可控)
# v5:補 gawk — yosys memories suite 需要它(ubuntu 預設只有 mawk,上輪 SKIP)
STAGED="oss-eda-ubuntu-prereq:5"
# 掛載的工作樹(預設 repo 本體;測 Linux 時請指向 git archive 解壓的獨立副本,
# 避免容器把 Linux ELF 裝進與 macOS 共用的 _toolchain)
WORKDIR="${WORKDIR:-$(pwd)}"
CID="oss-eda-prereq-tmp"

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

echo "== 階段二:斷網離線建置(workdir=$WORKDIR)=="
docker run --rm \
    -v "$WORKDIR":/work -w /work \
    ${BUILD_START:+-e START="$BUILD_START"} \
    ${BUILD_GROUP:+-e GROUP="$BUILD_GROUP"} \
    ${BUILD_STAGE:+-e STAGE="$BUILD_STAGE"} \
    -e "REGRESSION_GIT_SHA=$(git rev-parse --short HEAD 2>/dev/null || echo n/a)" \
    -e "REGRESSION_HARDWARE=$( (sysctl -n machdep.cpu.brand_string 2>/dev/null \
        || grep -m1 "model name" /proc/cpuinfo 2>/dev/null | cut -d: -f2 \
        || echo n/a) | sed 's/^ *//' ) (docker host)" \
    --network none \
    "$STAGED" bash -c '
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
tools/build.sh
tools/verify.sh
tools/regression.sh
tools/audit-offline.sh
'
