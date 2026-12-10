#!/usr/bin/env bash
# boost — 靜態庫 → _libs/boost(nextpnr / openFPGALoader / OpenROAD 依賴)
# vendored 樹已 slim(無 doc/status/tests);只編需要的 compiled libs。
# OpenROAD(find_package(Boost CONFIG) + Boost_USE_STATIC_LIBS=ON)額外需要
# json/serialization/random/container/stacktrace/chrono/atomic。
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
    --with-libraries=program_options,filesystem,thread,iostreams,regex,json,serialization,random,container,stacktrace,chrono,atomic

./b2 -j"$NPROC" \
    --prefix="$LIBS_ROOT/boost" \
    --layout=system \
    link=static threading=multi variant=release cxxflags=-fPIC \
    --with-program_options --with-system --with-filesystem \
    --with-thread --with-iostreams --with-regex \
    --with-json --with-serialization --with-random --with-container \
    --with-stacktrace --with-chrono --with-atomic \
    -sZLIB_INCLUDE="$LIBS_ROOT/zlib/include" \
    -sZLIB_LIBPATH="$LIBS_ROOT/zlib/lib" \
    install
# 註:iostreams 必須帶 zlib 支援(OpenROAD odb/utl 的 gzip 功能用 boost::iostreams
# 的 zlib 符號)。macOS 會自動抓 SDK zlib 蒙混,裸 Linux 不餵就整組符號缺席。
# 驗證 CMake CONFIG 檔(b2 install 會生成 lib/cmake/Boost-<ver>/BoostConfig.cmake)
ls "$LIBS_ROOT/boost"/lib/cmake/Boost-*/BoostConfig.cmake >/dev/null 2>&1 || {
    echo "BoostConfig.cmake 未生成 — OpenROAD 需以 CONFIG mode 找 boost" >&2; exit 1; }
