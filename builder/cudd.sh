#!/usr/bin/env bash
# CUDD 3.0.0 — OpenSTA 的 BDD 引擎(The-OpenROAD-Project fork)
# fork 樹無 configure,需 autoreconf(_toolchain 的 autoconf/automake/libtool);
# LT_INIT(disable-shared)已寫死靜態 → 直接 configure。
set -e
src="$(prepare_src cudd)"
cd "$src"

autoreconf -fi
./configure --prefix="$LIBS_ROOT/cudd" CFLAGS="-O2 -fPIC" CXXFLAGS="-O2 -fPIC"
make -j"$NPROC" >/dev/null
make install >/dev/null

# autotools install 僅裝 cudd.h;OpenSTA/OpenROAD 另需 cuddInt.h、cuddObj.hh、
# util.h 等 — 把全部標頭攤平進 include/(皆為相對 include,攤平可解)
mkdir -p "$LIBS_ROOT/cudd/include"
for d in cudd util epd mtr st mtr cuddObj; do
    [ -d "$d" ] && cp -p "$d"/*.h "$d"/*.hh "$LIBS_ROOT/cudd/include/" 2>/dev/null || true
done
cp -p cudd/*.hh "$LIBS_ROOT/cudd/include/" 2>/dev/null || true
ls "$LIBS_ROOT/cudd/include" | head -8
[ -f "$LIBS_ROOT/cudd/include/cudd.h" ] || { echo "cudd.h 未安裝" >&2; exit 1; }
