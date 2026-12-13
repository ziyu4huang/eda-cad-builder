#!/usr/bin/env bash
# _builds/make-u22gcc13-image.sh — ubuntu 22.04 + gcc-13 前置映像(可從頭重建;重現路徑)
# 用法:bash _builds/make-u22gcc13-image.sh [--force]
#   --force = 先 rmi 舊映像,完全從 ubuntu:22.04 base 重建(重現性)
# 產物:oss-eda-ubuntu-prereq-u22gcc13:1
# 內容 = test-linux-docker.sh 階段一前置(build-essential/perl/xz/ca-certificates/gawk;
#        刻意無 python3/cmake/bzlib.h — 離線前置檢查契約)+ ubuntu-toolchain-r/test PPA
#        的 gcc-13/g++-13,update-alternatives 把 cc/c++/gcc/g++ 指到 13。
# 對齊公司落地機約束:Ubuntu 22(glibc 2.35)+ gcc-13;glibc 不變,只換編譯器。
# 本腳本為「有網路機」工具(同 vendor.sh / 階段一語意),離線端只用其產物映像。
set -e
TAG="oss-eda-ubuntu-prereq-u22gcc13:1"
CID="u22gcc13-img-tmp"

if [ "${1:-}" = "--force" ]; then
    docker rmi -f "$TAG" >/dev/null 2>&1 || true
fi
if docker image inspect "$TAG" >/dev/null 2>&1; then
    echo "$TAG 已存在(--force 可從頭重建)"
    exit 0
fi

docker rm -f "$CID" >/dev/null 2>&1 || true
docker run -d --platform linux/arm64 --name "$CID" ubuntu:22.04 sleep infinity >/dev/null
docker exec "$CID" bash -c '
    set -e
    export DEBIAN_FRONTEND=noninteractive
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends \
        build-essential perl xz-utils ca-certificates gawk gnupg \
        software-properties-common >/dev/null
    add-apt-repository -y ppa:ubuntu-toolchain-r/test >/dev/null
    apt-get update -qq
    apt-get install -y -qq --no-install-recommends gcc-13 g++-13 >/dev/null
    # c++/cc 已是既有 master alternative(g++/gcc 套件註冊),只能各自加高優先項,
    # 不能互當 slave(alternatives:master 不能做別人的 slave)
    update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-13 100 \
        --slave /usr/bin/g++ g++ /usr/bin/g++-13
    update-alternatives --install /usr/bin/cc cc /usr/bin/gcc-13 100
    update-alternatives --install /usr/bin/c++ c++ /usr/bin/g++-13 100
    # software-properties-common/add-apt-repository 以 python3 實作(PPA 註冊後即不需要)
    # → purge 回收,維持「無 python3」離線前置契約(套件自建 CPython)
    apt-get purge -y -qq python3 >/dev/null
    apt-get autoremove --purge -y -qq >/dev/null
    echo "=== 映像內驗證 ==="
    echo "cc  = $(cc --version | head -1)"
    echo "c++ = $(c++ --version | head -1)"
    if command -v python3 >/dev/null 2>&1; then
        echo "python3 仍存在 — 離線前置契約破壞"; exit 1
    fi
    echo "python3 不存在 ✓(套件自建 CPython)"
    echo "cmake(刻意不裝,vendored 自舉):$(command -v cmake || echo 不存在 ✓)"
    [ ! -f /usr/include/bzlib.h ] && echo "bzlib.h 不存在 ✓(bzip2 vendored)"
    echo "glibc = $(ldd --version | head -1 | awk "{print \$NF}")"
'
docker commit "$CID" "$TAG" >/dev/null
docker rm -f "$CID" >/dev/null
echo "完成:$TAG(--force 可從頭重建)"
