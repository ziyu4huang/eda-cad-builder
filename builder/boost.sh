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
./bootstrap.sh --with-toolset="$toolset" \
    --with-libraries=program_options,system,filesystem,thread,iostreams,regex

./b2 -j"$NPROC" \
    --prefix="$LIBS_ROOT/boost" \
    --layout=system \
    link=static threading=multi variant=release \
    -sZLIB_SOURCE="$SRC_DIR/zlib" \
    -sZLIB_LIBPATH="$LIBS_ROOT/zlib/lib" \
    --with-program_options --with-system --with-filesystem \
    --with-thread --with-iostreams --with-regex \
    install
