#!/usr/bin/env bash
# swig 4.3 — OpenROAD find_package(SWIG 4.3 REQUIRED)/OpenSTA 的 swig 生成器
# release tarball 為 repo 快照,需 autogen.sh 生成 configure(_toolchain 有 autoconf);
# pcre2 以我們的靜態建置供應(pcre2-config 進 PATH 即被 configure 採用)
set -e
cd "$(prepare_src swig)"

./autogen.sh
./configure --prefix="$LIBS_ROOT/swig" \
    PCRE2_CONFIG="$LIBS_ROOT/pcre2/bin/pcre2-config"
make -j"$NPROC" >/dev/null
make install >/dev/null

"$LIBS_ROOT/swig/bin/swig" -version | head -2
