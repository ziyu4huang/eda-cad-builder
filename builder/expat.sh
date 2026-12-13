#!/usr/bin/env bash
# expat 2.11.0 — libexpat.a → _libs/expat;Linux 另佈 shared libexpat.so.1 → stage/lib
#
# 動機:klayout 官方 manylinux wheel 的全部核心 .so(tlcore/dbcore/…/db_plugins)
# 都 DT_NEEDED libexpat.so.1。manylinux 白名單不捆 expat → 裸離線 Linux 必缺
# (prereq 映像無 libexpat1,phase 7 首次 Linux 全測即炸在 `import klayout.db`)。
# darwin wheel 以 install name 指向 macOS 內建 /usr/lib/libexpat.1.dylib,不受影響。
#
# 佈署:
#   - static libexpat.a + 標頭 → _libs/expat(未來 B5 從源建 klayout CLI 的依賴;
#     慣例同 _libs/bzip2:static PIC)
#   - shared libexpat.so.1* → stage/lib(僅 Linux;environment/verify.sh 的
#     LD_LIBRARY_PATH 已涵蓋 stage/lib,wheel 的 .so 執行期即解析)。darwin 不佈:
#     verify.sh 在 darwin 設的是 DYLD_LIBRARY_PATH,佈了反而蓋過系統版 — 非必要。
set -e
cd "$(prepare_src expat)"
./configure --prefix="$LIBS_ROOT/expat" --with-pic \
    --without-examples --without-tests --without-docbook
make -j "$NPROC"
make install MAKEINFO=true
# shared → stage/lib(僅 Linux;SONAME libexpat.so.1 與 manylinux wheel 的
# DT_NEEDED 一致,ABI 自 expat 1.95 起穩定,版本新舊無妨)
case "$(uname -s)" in
    Linux)
        mkdir -p "$STAGE_ROOT/lib"
        cp -p "$LIBS_ROOT/expat/lib"/libexpat.so.1* "$STAGE_ROOT/lib/"
        step "expat 完成(static → _libs/expat;shared .so.1 → stage/lib)"
        ;;
    *)
        step "expat 完成(static → _libs/expat;darwin wheel 用系統 libexpat,不佈 shared)"
        ;;
esac
ls -la "$LIBS_ROOT/expat/lib"
