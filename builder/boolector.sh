#!/usr/bin/env bash
# boolector — SMT/Btor solver(boolector + btormc;sbt btor 引擎用 btormc)
# deps:cadical(--only-cadical 縮減依賴面;lingeling/minisat/picosat/cms 不用)
# configure.sh --path 帶入 vendored cadical/btor2tools
set -e
cd "$(prepare_src boolector)"

# CMAKE_OPTS:configure.sh 會併進 cmake 呼叫(cmake 4 的舊 min-version 相容)
CMAKE_OPTS="-DCMAKE_POLICY_VERSION_MINIMUM=3.5" ./configure.sh \
    --only-cadical \
    --no-testing \
    --prefix / \
    --path "$LIBS_ROOT/cadical" \
    --path "$LIBS_ROOT/btor2tools"

cmake --build build -j"$NPROC"
DESTDIR="$OUTPUT_DIR" cmake --install build --prefix /

for b in boolector btormc btoruntrace btorimc btormbt; do
    [ -f "$OUTPUT_DIR/bin/$b" ] && "$STRIP" "$OUTPUT_DIR/bin/$b" 2>/dev/null || true
done
ls "$OUTPUT_DIR/bin" | grep -E "^(boolector|btormc)" || true
"$OUTPUT_DIR/bin/boolector" --version | head -2
