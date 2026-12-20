#!/usr/bin/env bash
# ngspice — SPICE 電路模擬器(console binary;離線最小依賴建置)
# - --with-readline=no:用內建 tecla 行編輯,不拖 vendored readline 的 curses 依賴鏈
# - --enable-xspice:上游 47 的 cktsopt.c 無條件引用 #ifdef XSPICE 保護的
#   OPT_ENH_RSHUNT(cktsopt.c:244/254)→ --disable-xspice 必炸;開啟繞過
# - without-x / cider off / openmp off:headless batch 最小面
# - --enable-relpath:script 查找相對執行檔,套件樹可搬遷
# - --disable-maintainer-mode:第二道防線(見 docs/pitfalls.md「git checkout mtime
#   skew」)。configure.ac 的 AM_MAINTAINER_MODE([enable]) 讓重生規則預設開啟
#   (configure: USE_MAINTAINER_MODE=yes),此 flag 把 Makefile 內
#   $(ACLOCAL_M4)/configure/Makefile.in 與 BUILT_SOURCES(.y/.l)的重建規則整批
#   註解 — 即使 touch 鏈漏掉某檔、或第三方拿 vendor 樹在裸機(RH8/Ubuntu 22.04,
#   host automake 無 aclocal-1.16)手工建置,make 也不會嘗試重生 → Error 127 根除
# - fftw:--with-fftw3 預設 yes,configure 以 AC_CHECK_HEADERS / AC_CHECK_LIB 找 fftw3.h /
#   libfftw3 → CPPFLAGS / LDFLAGS 指到 _libs/fftw(builder/fftw.sh 靜態庫;絕不解析到系統
#   標頭)。AC_CHECK_LIB 的測試程式在 Linux 需要 -lm(libfftw3.a 的物件引用數學函式)→
#   LIBS 預帶 -lm。無 FFTW 時 `fft` 走內建實作,矩形窗下頻譜行為不同 — 官方 ADB verifier
#   image 的 ngspice 連 libfftw3,對齊其組態(verify gate「ngspice fft(FFTW)」對拍)
set -e
cd "$(prepare_src ngspice)"

# --- autotools mtime 鏈正規化(見 docs/pitfalls.md「git checkout mtime skew」)---
# vendor 樹經 git 傳輸(clone/worktree)後,全樹 mtime = checkout 當下、依 index
# (字母)序遞增 → 「產生物比來源舊」的假象;Linux GNU make ≥ 4.3(ns 精度)會
# 觸發 maintainer-mode 重生:aclocal.m4 ← configure.ac → missing aclocal-1.16
# → Error 127、BUILT_SOURCES(parse-bison/inpptree-parser/cmpp 的 yacc/lex 產物)
# ← .y/.l。release tarball 的 mtime 鏈原本正確;macOS make 3.81 只做秒級比較會
# 蒙混(全秒相等 = 不重生)。依依賴序(舊 → 新)touch,徹底解除所有重生規則:
# 來源(.ac/.am/.m4/.y/.l/adms 模板)→ aclocal.m4 → configure/config.h.in →
# 全部 Makefile.in → yacc/lex 產生物。
find . \( -name '*.ac' -o -name '*.am' -o -name '*.m4' -o -name '*.y' -o -name '*.l' \
          -o -name '*.admst' \) -exec touch {} +
find . -name aclocal.m4 -exec touch {} +
touch configure src/include/ngspice/config.h.in
find . \( -name 'Makefile.in' -o -name 'GNUmakefile.in' \) -exec touch {} +
touch src/frontend/parse-bison.c src/frontend/parse-bison.h src/frontend/parse-bison-y.h
touch src/spicelib/parser/inpptree-parser.c src/spicelib/parser/inpptree-parser.h \
      src/spicelib/parser/inpptree-parser-y.h
touch src/xspice/cmpp/ifs_yacc.c src/xspice/cmpp/ifs_yacc.h src/xspice/cmpp/ifs_yacc_y.h \
      src/xspice/cmpp/mod_yacc.c src/xspice/cmpp/mod_yacc.h src/xspice/cmpp/mod_yacc_y.h \
      src/xspice/cmpp/ifs_lex.c src/xspice/cmpp/mod_lex.c

./configure --prefix=/ \
    --disable-maintainer-mode \
    --with-readline=no \
    --without-x \
    --enable-xspice \
    --disable-cider \
    --disable-openmp \
    --enable-relpath \
    --disable-debug \
    CPPFLAGS="-I$LIBS_ROOT/fftw/include" \
    LDFLAGS="-L$LIBS_ROOT/fftw/lib" \
    LIBS="-lm" \
    CFLAGS="-O2"

make -j"$NPROC" >/dev/null
make install DESTDIR="$OUTPUT_DIR" >/dev/null

# 驗證:console binary 可啟動並印出版本
"$OUTPUT_DIR/bin/ngspice" -v 2>&1 | grep -q "ngspice" \
    && echo "ngspice binary smoke OK"
# fftw 必須真的連進來(configure 找不到會靜默退回內建 FFT):config.h 有 define、
# binary 有符號(輸出寫檔再 grep — 鐵則 5;nm | grep -q 的早退會讓 nm 吃 SIGPIPE)
grep -q '#define HAVE_LIBFFTW3' src/include/ngspice/config.h \
    || { echo "ngspice configure 沒找到 fftw3(檢查 _libs/fftw 與 CPPFLAGS/LDFLAGS)" >&2; exit 1; }
nm "$OUTPUT_DIR/bin/ngspice" > nm.txt 2>/dev/null || true
grep -qE ' T _?fftw_execute$' nm.txt \
    || { echo "ngspice binary 沒有 fftw 符號(靜態連結失敗?)" >&2; exit 1; }
rm -f nm.txt
echo "ngspice fftw linked OK"
