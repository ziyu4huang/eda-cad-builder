#!/usr/bin/env bash
# eqy — 等價檢查前端(python + 3 個 yosys C++ plugins)
# plugins 手動編譯(執行期由 yosys dlopen)。v0.71 的 yosys-config 由 CMake 生成:
# --cxxflags 的 include 是 configure prefix 的 FULL 路徑(/usr/share/yosys/include,
# 建置期無效 → sed 折回 stage)、--linkflags 已含 darwin 的 -undefined dynamic_lookup
# (平台差異由 configure 烤進,不再需要 per-OS case)
set -e
cd "$(prepare_src eqy)"

YC="$STAGE_ROOT/bin/yosys-config"
CXX_BIN=$("$YC" --cxx)
# ENABLE_TCL 後 yosys_common.h 會 include <tcl.h> → 補 vendored tcl include
CXXFLAGS_REAL=$("$YC" --cxxflags | sed "s|-I/usr/|-I$STAGE_ROOT/|g")" -I$LIBS_ROOT/tcl/include"
LINKFLAGS_REAL=$("$YC" --linkflags)
grep -q "$STAGE_ROOT" <<<"$CXXFLAGS_REAL" \
    || { echo "eqy: yosys-config 的 include 折回未命中(v0.71 yosys-config 輸出格式變了)"; exit 1; }

for cc in eqy_combine eqy_partition eqy_recode; do
    # shellcheck disable=SC2086
    "$CXX_BIN" $CXXFLAGS_REAL $LINKFLAGS_REAL -o "src/$cc.so" -shared "src/$cc.cc"
done

install -d "$OUTPUT_DIR/bin" \
           "$OUTPUT_DIR/share/yosys/python3" \
           "$OUTPUT_DIR/share/yosys/plugins"
install -m 644 src/eqy_job.py "$OUTPUT_DIR/share/yosys/python3/"
install -m 755 src/eqy_combine.so src/eqy_partition.so src/eqy_recode.so \
    "$OUTPUT_DIR/share/yosys/plugins/"
# bin/eqy:同上游 install 規則的 sed(修 sys.path 與版本字串)
sed -e 's|##yosys-sys-path##|sys.path += [os.path.dirname(__file__) + p for p in ["/share/python3", "/../share/yosys/python3"]]|;' \
    -e "s|##yosys-release-version##|release_version = 'EQY (vendored yosys v0.71)'|;" \
    src/eqy.py > "$OUTPUT_DIR/bin/eqy"
chmod +x "$OUTPUT_DIR/bin/eqy"

ls "$OUTPUT_DIR/share/yosys/plugins" | tr '\n' ' '; echo
# smoke 用套件 python(執行期 source environment 後 env python3 即套件 python)
"$STAGE_ROOT/bin/python3" "$OUTPUT_DIR/bin/eqy" --help 2>&1 | head -3 || true
