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

# 相容補丁(abseil 20250512 的已知缺陷,上游 2026 已修):check_op 的
# Detect 對「無 operator<< 也無 AbslStringify」的型別(hash map iterator 等)
# 沒有最終 fallback → CHECK_NE(it, end()) 直接編譯失敗。補一條 void* fallback
# (SFINAE-only,可 stream 的型別行為不變;僅影響失敗訊息的印出內容)
"$STAGE_ROOT/bin/python3" - "$LIBS_ROOT/abseil/include/absl/log/internal/check_op.h" <<'PYEOF'
import sys, pathlib
p = pathlib.Path(sys.argv[1])
s = p.read_text()
anchor = 'Detect(...);  // Ellipsis has lowest preference when int passed.\n}  // namespace detect_specialization'
if 'DetectCompatFallback' not in s:
    new = ('Detect(...);  // Ellipsis has lowest preference when int passed.\n\n'
           '// Compat fallback (vendored-abseil 20250512; upstream fixed in 2026):\n'
           '// types with neither operator<< nor AbslStringify (e.g. hash map\n'
           '// iterators) otherwise fail to compile in CHECK_* macros.\n'
           'template <typename T>\n'
           'class StreamlessWrapper {\n'
           ' public:\n'
           '  explicit StreamlessWrapper(const T& v ABSL_ATTRIBUTE_LIFETIME_BOUND) : v_(v) {}\n'
           '  friend std::ostream& operator<<(std::ostream& os,\n'
           '                                  const StreamlessWrapper& wrapper) {\n'
           '    return os.write("<unprintable>", 13);\n'
           '  }\n'
           ' private:\n'
           '  const T& v_;\n'
           '};\n'
           'template <typename T>\n'
           'std::enable_if_t<!HasAbslStringify<T>::value, StreamlessWrapper<T>>\n'
           'Detect(...);  // Compat fallback: non-streamable types (2026 upstream fix).\n'"
           '}  // namespace detect_specialization\n')
    s = s.replace(anchor, new)
    p.write_text(s)
PYEOF
