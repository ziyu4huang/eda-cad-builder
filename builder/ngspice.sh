#!/usr/bin/env bash
# ngspice — SPICE 電路模擬器(console binary;離線最小依賴建置)
# - --with-readline=no:用內建 tecla 行編輯,不拖 vendored readline 的 curses 依賴鏈
# - --enable-xspice:上游 47 的 cktsopt.c 無條件引用 #ifdef XSPICE 保護的
#   OPT_ENH_RSHUNT(cktsopt.c:244/254)→ --disable-xspice 必炸;開啟繞過
# - without-x / cider off / openmp off:headless batch 最小面
# - --enable-relpath:script 查找相對執行檔,套件樹可搬遷
set -e
cd "$(prepare_src ngspice)"

./configure --prefix=/ \
    --with-readline=no \
    --without-x \
    --enable-xspice \
    --disable-cider \
    --disable-openmp \
    --enable-relpath \
    --disable-debug \
    CFLAGS="-O2"

make -j"$NPROC" >/dev/null
make install DESTDIR="$OUTPUT_DIR" >/dev/null

# 驗證:console binary 可啟動並印出版本
"$OUTPUT_DIR/bin/ngspice" -v 2>&1 | grep -q "ngspice" \
    && echo "ngspice binary smoke OK"
