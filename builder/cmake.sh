#!/usr/bin/env bash
# cmake — 離線機自舉:host 編譯器 bootstrap → _toolchain/bin/cmake
# (與 m4/autoconf 同類:建置期工具,run_component PATH 前置自動生效,
#  不進套件 stage)
# 為何 bundle:上游 openroad CMakeLists 有 cmake_policy(SET CMP0144 NEW)
# (需 cmake ≥ 3.27;Ubuntu 22.04 內建 3.22 → configure 直接 fatal
# "Policy CMP0144 is not known"),裸機 host cmake 版本不可控。bundle 後
# 兩平台版本統一,cmake_old_ok(CMAKE_POLICY_VERSION_MINIMUM=3.5,cmake 4
# 對舊 min-version 專案的赦免旗標)也才有跨平台一致的語意。
# bootstrap 零外部依賴:--no-system-libs 全用自帶 bundled third-party
# (curl/libuv/expat/rhash…),連結成單一 cmake binary;前置只要 make+cc/c++
set -e
src="$(prepare_src cmake)"
# patch 系列:patches/cmake/NNNN-*.patch 依檔名字典序套用(慣例見 patches/README.md)
# 0001 = slim 配合:Tests//Auxiliary/ 不進 repo,頂層 CMakeLists 無條件引用會炸
# (configure_file(Tests/.NoDartCoverage) 還在 if(BUILD_TESTING) 之外)
for p in "$PATCHES_DIR"/cmake/*.patch; do patch -d "$src" -p1 < "$p"; done
cd "$src"
# CMAKE_USE_OPENSSL=OFF:離線機無 libssl-dev,cmake 自身 bundled 傳輸庫的
# TLS 關閉(macOS 是被 brew openssl 蒙混;我們零網路,無 TLS 需求)
./bootstrap --prefix="$TOOLCHAIN_ROOT" --parallel="$NPROC" --no-system-libs \
    -- -DBUILD_TESTING=OFF -DCMAKE_USE_OPENSSL=OFF
make -j"$NPROC" >/dev/null
make install >/dev/null
"$TOOLCHAIN_ROOT/bin/cmake" --version
