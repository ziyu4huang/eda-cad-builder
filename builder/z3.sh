#!/usr/bin/env bash
# z3 — SMT solver(smtbmc 引擎;靜態連結,單一 z3 binary)
# Z3_INCLUDE_GIT_HASH/DESCRIBE=OFF:vendored 樹無 .git,避免 cmake 找 git describe
set -e
cd "$(prepare_src z3)"

# z3 的 configure/build 腳本需要 Python3 Interpreter(self-contained:用套件 python)
cmake -B build -S . \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/ \
    -DBUILD_SHARED_LIBS=OFF \
    -DZ3_INCLUDE_GIT_HASH=OFF \
    -DZ3_INCLUDE_GIT_DESCRIBE=OFF \
    -DZ3_BUILD_PYTHON_BINDINGS=OFF \
    -DZ3_USE_LIB_GMP=OFF \
    -DZ3_ENABLE_EXAMPLE_TARGETS=OFF \
    -DCMAKE_INSTALL_BINDIR=bin \
    -DCMAKE_INSTALL_LIBDIR=lib \
    -DCMAKE_INSTALL_INCLUDEDIR=include \
    -DCMAKE_INSTALL_PKGCONFIGDIR=lib/pkgconfig \
    -DCMAKE_INSTALL_Z3_CMAKE_PACKAGE_DIR=lib/cmake/z3 \
    -DPython3_EXECUTABLE="$STAGE_ROOT/bin/python3" \
    -DCMAKE_POLICY_VERSION_MINIMUM=3.5
cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build

# 防禦:z3 的 GNUInstallDirs 若仍吐 usr/(版本差異)→ 併回套件根
if [ -d "$OUTPUT_DIR/usr" ]; then
    mkdir -p "$OUTPUT_DIR/share"
    cp -R "$OUTPUT_DIR/usr/share"/. "$OUTPUT_DIR/share"/ 2>/dev/null || true
    for d in bin lib include; do
        [ -d "$OUTPUT_DIR/usr/$d" ] && cp -R "$OUTPUT_DIR/usr/$d"/. "$OUTPUT_DIR/$d"/ || true
    done
    rm -rf "$OUTPUT_DIR/usr"
fi

"$STRIP" "$OUTPUT_DIR/bin/z3" || true
"$OUTPUT_DIR/bin/z3" -version
