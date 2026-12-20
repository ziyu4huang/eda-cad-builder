#!/usr/bin/env bash
# protobuf v31.1 — or-tools 的 proto 序列化(protoc 編譯器 + libprotobuf)
# absl 用我們的靜態建置;vendored 樹已含 third_party/utf8_range 子模組
set -e
cmake -B build -S "$(prepare_src protobuf)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/protobuf" \
    -DCMAKE_PREFIX_PATH="$LIBS_ROOT/abseil" \
    -Dprotobuf_BUILD_TESTS=OFF \
    -Dprotobuf_BUILD_SHARED_LIBS=OFF \
    -Dprotobuf_BUILD_EXAMPLES=OFF \
    -Dprotobuf_BUILD_PROTOC_BINARIES=ON \
    -Dprotobuf_ABSL_PROVIDER=package \
    -DABSL_ROOT_DIR="$LIBS_ROOT/abseil"
cmake --build build -j"$NPROC"
cmake --install build >/dev/null
