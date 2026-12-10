#!/usr/bin/env bash
# eqy — 等價檢查前端(python + 3 個 yosys C++ plugins)
# plugins 用 yosys-config --build 編;但我們 prefix=/ + DESTDIR stage,
# yosys-config 吐出 /share/... 路徑在建置期無效 → 以「print 模式」取真旗標、
# sed 修路徑、手動編譯(yosys ENABLE_PLUGINS=1:plugins 執行期由 yosys dlopen)
set -e
cd "$(prepare_src eqy)"

YC="$STAGE_ROOT/bin/yosys-config"
CXX_BIN=$("$YC" --cxx)
# ENABLE_TCL 後 yosys_common.h 會 include <tcl.h> → 補 vendored tcl include
CXXFLAGS_REAL=$("$YC" --cxxflags | sed "s|-I/|-I$STAGE_ROOT/|g")" -I$LIBS_ROOT/tcl/include"
LINKFLAGS_REAL=$("$YC" --linkflags | sed "s|-L/|-L$STAGE_ROOT/|g")

for cc in eqy_combine eqy_partition eqy_recode; do
    case "$(uname)" in
        Darwin) EXTRA="-undefined dynamic_lookup" ;;
        *)      EXTRA="" ;;
    esac
    # shellcheck disable=SC2086
    "$CXX_BIN" $CXXFLAGS_REAL $LINKFLAGS_REAL -o "src/$cc.so" -shared $EXTRA "src/$cc.cc"
done

install -d "$OUTPUT_DIR/bin" \
           "$OUTPUT_DIR/share/yosys/python3" \
           "$OUTPUT_DIR/share/yosys/plugins"
install -m 644 src/eqy_job.py "$OUTPUT_DIR/share/yosys/python3/"
install -m 755 src/eqy_combine.so src/eqy_partition.so src/eqy_recode.so \
    "$OUTPUT_DIR/share/yosys/plugins/"
# bin/eqy:同上游 install 規則的 sed(修 sys.path 與版本字串)
sed -e 's|##yosys-sys-path##|sys.path += [os.path.dirname(__file__) + p for p in ["/share/python3", "/../share/yosys/python3"]]|;' \
    -e "s|##yosys-release-version##|release_version = 'EQY (vendored yosys-0.44)'|;" \
    src/eqy.py > "$OUTPUT_DIR/bin/eqy"
chmod +x "$OUTPUT_DIR/bin/eqy"

ls "$OUTPUT_DIR/share/yosys/plugins" | tr '\n' ' '; echo
# smoke 用套件 python(執行期 source environment 後 env python3 即套件 python)
"$STAGE_ROOT/bin/python3" "$OUTPUT_DIR/bin/eqy" --help 2>&1 | head -3 || true
