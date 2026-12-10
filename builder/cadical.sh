#!/usr/bin/env bash
# cadical — SAT solver(boolector 與 bitwuzla 的後端;靜態庫 + 標頭)
# 套用 bitwuzla wrap 的 2 個修正(patch 已以 overlay 檔形式存在 packagefiles/cadical):
#   0001 restore-clauses / 0002 prefix-bundled-kitten-symbols
# cadical 無 make install:標頭(lib)手動佈到 $LIBS_ROOT/cadical
# 標頭雙佈局:頂層(ccadical.h,給 boolector FindCaDiCaL)+ include/cadical/(給 bitwuzla)
set -e
cd "$(prepare_src cadical)"

for f in "$SRC_DIR"/bitwuzla/subprojects/packagefiles/cadical/src/*.cc \
         "$SRC_DIR"/bitwuzla/subprojects/packagefiles/cadical/src/*.hpp \
         "$SRC_DIR"/bitwuzla/subprojects/packagefiles/cadical/src/*.h; do
    [ -e "$f" ] || continue
    cp "$f" src/
done

./configure CXXFLAGS="-O2"
make -j"$NPROC" >/dev/null

mkdir -p "$LIBS_ROOT/cadical/lib" "$LIBS_ROOT/cadical/include/cadical"
cp build/libcadical.a "$LIBS_ROOT/cadical/lib/"
for h in ccadical.h cadical.hpp tracer.hpp; do
    cp "src/$h" "$LIBS_ROOT/cadical/include/$h"
    cp "src/$h" "$LIBS_ROOT/cadical/include/cadical/$h"
done

step "cadical installed: $(ls "$LIBS_ROOT/cadical/lib" "$LIBS_ROOT/cadical/include" | tr '\n' ' ')"
