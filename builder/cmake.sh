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
cd "$(prepare_src cmake)"
./bootstrap --prefix="$TOOLCHAIN_ROOT" --parallel="$NPROC" --no-system-libs
make -j"$NPROC" >/dev/null
make install >/dev/null
"$TOOLCHAIN_ROOT/bin/cmake" --version
