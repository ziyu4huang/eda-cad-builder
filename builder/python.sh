#!/usr/bin/env bash
# python — 套件內 CPython runtime(建置序列第一個組件;之後一切 python 都用它)
# - SHARED libpython(--enable-shared):cocotb 的 VPI 模組、pytrellis bindings
#   等必須連 shared libpython — Linux 的 static libpython 非 PIC,連進 shared
#   object 必炸(relocation error);macOS 則會與 consumer 重複嵌兩份 interpreter
# - relocation:prefix 由 argv0 推導 → rpath 用 @loader_path(macOS)/$ORIGIN
#   (Linux)指 bin/../lib;libpython 的 install_name 壓成 @rpath,consumer 端
#   由各自 rpath 或 environment 的 LD/DYLD_LIBRARY_PATH 收斂
# - ctypes 連 vendored libffi(libffi 需先建);zlib 模組連 vendored zlib
# - --without-ensurepip + --disable-test-modules:套件樹由 builder 完整安裝,離線無 pip/ssl 需求
# - 之後所有建置期 python(meson/pytrellis/chipdb bba)一律用 $STAGE_ROOT/bin/python3
set -e
cd "$(prepare_src cpython)"

# vendored libffi/zlib/sqlite 給 configure 探測(ctypes、zlib、_sqlite3 模組)
# LDFLAGS 額外帶 pthread/dl/m:靜態 libsqlite3.a 的連結檢測(-lsqlite3)需要這些依賴
export PKG_CONFIG_PATH="$LIBS_ROOT/libffi/lib/pkgconfig:$LIBS_ROOT/zlib/lib/pkgconfig:$LIBS_ROOT/sqlite/lib/pkgconfig:${PKG_CONFIG_PATH:-}"
export CPPFLAGS="-I$LIBS_ROOT/libffi/include -I$LIBS_ROOT/zlib/include -I$LIBS_ROOT/sqlite/include ${CPPFLAGS:-}"
case "$(uname)" in
    Darwin)
        export LDFLAGS="-L$LIBS_ROOT/libffi/lib -L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/sqlite/lib \
            -Wl,-rpath,@loader_path/../lib -Wl,-install_name,@rpath/libpython3.12.dylib ${LDFLAGS:-}" ;;
    *)
        # Linux 不設 rpath:$ORIGIN 在 CPython 的遞迴展開 LDFLAGS 裡會被 make
        # 多輪吃掉(試過 $ORIGIN/$$ORIGIN/$$$$ORIGIN,結果 RIGIN/空/PID);改與
        # vvp 同契約 — run_component 與 environment 的 LD_LIBRARY_PATH 收斂
        export LDFLAGS="-L$LIBS_ROOT/libffi/lib -L$LIBS_ROOT/zlib/lib -L$LIBS_ROOT/sqlite/lib \
            -lpthread -ldl -lm ${LDFLAGS:-}" ;;
esac

./configure --prefix=/ \
    --without-ensurepip \
    --disable-test-modules \
    --enable-shared \
    CFLAGS="-O2"

make -j"$NPROC" >/dev/null

# macOS:configure 以 prefix=/ 算出 install_name=/lib/libpython3.12.dylib(絕對路徑,
# 壓過 LDFLAGS 的 -install_name;make 本身靠 RUNSHARED=DYLD_LIBRARY_PATH 撐過)。
# 必須在 make install「前」改寫 build-tree dylib 的 id → 之後所有 consumer
# (pytrellis/cocotb VPI)的 dependency 才會天生記成 @rpath,relocatable。
# binary 的 dependency 同步改寫;arm64 macOS 改寫後需 ad-hoc 重簽。
# (python-build-standalone 同款做法。)
if [ "$(uname)" = "Darwin" ]; then
    # 產物在 build root:libpython3.12.dylib + python.exe(裝後成 bin/python3.12)
    install_name_tool -id @rpath/libpython3.12.dylib libpython3.12.dylib
    install_name_tool -change /lib/libpython3.12.dylib @rpath/libpython3.12.dylib python.exe
    codesign -f -s - libpython3.12.dylib python.exe
fi

make install DESTDIR="$OUTPUT_DIR" >/dev/null

# 驗證:套件 python 可啟動(shared libpython 由 rpath 定位)、ctypes/zlib 可載入
"$OUTPUT_DIR/bin/python3" -V
"$OUTPUT_DIR/bin/python3" -c 'import ctypes, zlib, sysconfig; print("python runtime smoke OK: ctypes+zlib shared=", ctypes.pythonapi is not None)'
