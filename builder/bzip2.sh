#!/usr/bin/env bash
# bzip2 1.0.8 — 靜態 libbz2.a → _libs/bzip2
# or-tools 兩處硬性 BZip2 依賴(cmake/system_deps.cmake 的 find_package(BZip2
# REQUIRED)與安裝版 ortoolsConfig.cmake 的 find_dependency(BZip2)),而裸離線
# Linux 無 libbz2-dev → find_package 直接爆;macOS 靠 SDK 內建 libbz2 蒙混。
# vendored 靜態庫讓兩平台統一解析到同一份,openroad 終端連結 libbz2.a、
# 不產生 libbz2.so runtime 依賴(builder/ortools.sh、builder/openroad.sh 指入)
set -e
cd "$(prepare_src bzip2)"
# 上游無 CMakeLists(1.0.8 官方 tarball);只建靜態庫(不需要 bzip2 CLI,
# stock FindBZip2 的 REQUIRED_VARS 只有 BZIP2_LIBRARIES + BZIP2_INCLUDE_DIR)。
# -fPIC:靜態庫最終被拉進 libortools.a(Phase 2 先例:static PIC 一律顯式)
make libbz2.a CFLAGS="-Wall -O2 -fPIC -D_FILE_OFFSET_BITS=64"
mkdir -p "$LIBS_ROOT/bzip2/include" "$LIBS_ROOT/bzip2/lib"
cp bzlib.h "$LIBS_ROOT/bzip2/include/"
cp libbz2.a "$LIBS_ROOT/bzip2/lib/"
ls -la "$LIBS_ROOT/bzip2/lib"
