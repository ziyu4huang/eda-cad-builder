#!/usr/bin/env bash
# toolchain — 離線機自建建置期工具:autoconf / bison / flex → _toolchain/
# (macOS 內建 bison 2.3 太舊,yosys/iverilog/verilator 需要 >= 3.x;
#  verilator/iverilog 的 git tree 需要 autoconf 生成 configure。)
set -e

step() { printf ' -> %s\n' "$*"; }

# ---- autoconf ---------------------------------------------------------------
cd "$SRC_DIR/autoconf"
step "autoconf: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- bison ------------------------------------------------------------------
cd "$SRC_DIR/bison"
step "bison: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- flex -------------------------------------------------------------------
cd "$SRC_DIR/flex"
step "flex: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet --disable-shared --enable-static
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- gperf ------------------------------------------------------------------
cd "$SRC_DIR/gperf"
step "gperf: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- pkg-config -------------------------------------------------------------
cd "$SRC_DIR/pkgconfig"
step "pkg-config: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --with-internal-glib --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- verify -----------------------------------------------------------------
step "versions: $($TOOLCHAIN_ROOT/bin/autoconf --version | head -1)"
step "versions: $($TOOLCHAIN_ROOT/bin/bison --version | head -1)"
step "versions: $($TOOLCHAIN_ROOT/bin/flex --version | head -1)"
step "versions: $($TOOLCHAIN_ROOT/bin/gperf --version | head -1)"
step "versions: $($TOOLCHAIN_ROOT/bin/pkg-config --version)"
