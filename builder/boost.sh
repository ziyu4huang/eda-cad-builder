#!/usr/bin/env bash
# boost — 靜態庫 → _libs/boost(nextpnr / openFPGALoader 依賴)
# vendored 樹已 slim(無 doc/status/tests);只編需要的 compiled libs。
set -e
cd "$(prepare_src boost)"

case "$ARCH_BASE" in
    darwin) toolset=clang ;;
    linux)  toolset=gcc ;;
    *) toolset=clang ;;
esac
# histogram 的 build.jam 用到 b2 5.2 的 <local-visibility> feature,
# tarball 自帶的 tools/build 不支援 → 剔除該庫的建置宣告(我們也不需要它)
rm -f libs/histogram/build.jam
./bootstrap.sh --with-toolset="$toolset" \
    --with-libraries=program_options,filesystem,thread,iostreams,regex

./b2 -j"$NPROC" \
    --prefix="$LIBS_ROOT/boost" \
    --layout=system \
    link=static threading=multi variant=release \
    --with-program_options --with-system --with-filesystem \
    --with-thread --with-iostreams --with-regex \
    install
# 註:nextpnr 只用 iostreams 的 mapped_file(無 zlib filter 需求),
# 故不餵 ZLIB_SOURCE,避免 b2 新版 zlib 模組兼容風險。
