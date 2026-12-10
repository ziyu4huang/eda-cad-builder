#!/usr/bin/env bash
# abseil-cpp 20250512.0 — OpenROAD 直接依賴(absl::synchronization)+
# or-tools/protobuf/re2 的基底;全靜態(套件可搬遷)
set -e
cmake -B build -S "$(prepare_src abseil)" \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX="$LIBS_ROOT/abseil" \
    -DCMAKE_CXX_STANDARD=17 \
    -DABSL_BUILD_TESTING=OFF \
    -DABSL_PROPAGATE_CXX_STD=ON \
    -DBUILD_SHARED_LIBS=OFF
cmake --build build -j"$NPROC"
cmake --install build >/dev/null
