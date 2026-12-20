#!/usr/bin/env bash
# toolchain — 離線機自建建置期工具:autoconf / bison / flex → _toolchain/
# (macOS 內建 bison 2.3 太舊,yosys/iverilog/verilator 需要 >= 3.x;
#  verilator/iverilog 的 git tree 需要 autoconf 生成 configure。)
set -e

step() { printf ' -> %s\n' "$*"; }

# ---- m4 (autoconf 2.72 requires >= 1.4.8; macOS ships 1.4.6) ----------------
cd "$(prepare_src m4)"
step "m4: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- autoconf ---------------------------------------------------------------
cd "$(prepare_src autoconf)"
step "autoconf: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- automake + libtool(cudd 3.0.0 的 autoreconf 需要)----------------------
cd "$(prepare_src automake)"
step "automake: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

cd "$(prepare_src libtool)"
step "libtool: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- bison ------------------------------------------------------------------
cd "$(prepare_src bison)"
step "bison: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- flex -------------------------------------------------------------------
cd "$(prepare_src flex)"
step "flex: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet --disable-shared --enable-static
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- gperf ------------------------------------------------------------------
cd "$(prepare_src gperf)"
step "gperf: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null

# ---- help2man (verilator 的 man page 生成需要) --------------------------------
cd "$(prepare_src help2man)"
step "help2man: configure"
./configure --prefix="$TOOLCHAIN_ROOT"
make install >/dev/null

# ---- pkg-config (pkgconf) ---------------------------------------------------
cd "$(prepare_src pkgconfig)"
step "pkgconf: configure"
./configure --prefix="$TOOLCHAIN_ROOT" --quiet
make -j"$NPROC" >/dev/null
make install >/dev/null
# pkgconf 不自帶 pkg-config 別名,補一個(CLI 相容)
ln -sf pkgconf "$TOOLCHAIN_ROOT/bin/pkg-config"

# ---- verify -----------------------------------------------------------------
for t in autoconf automake libtoolize bison flex gperf m4 pkg-config; do
    v="$($TOOLCHAIN_ROOT/bin/$t --version 2>/dev/null | head -1)"
    [ -n "$v" ] || { echo "toolchain $t 建置失敗" >&2; exit 1; }
    step "versions: $v"
done
