#!/usr/bin/env bash
# mcy — 突變覆蓋前端(純 python)
# 不跑 make install:它會連 gui(C++ GUI app)一起裝,MVP 無 GUI — 手動安裝主體
set -e
cd "$(prepare_src mcy)"

install -d "$OUTPUT_DIR/bin" "$OUTPUT_DIR/share/mcy/dash" "$OUTPUT_DIR/share/mcy/scripts"
install -m 755 mcy.py "$OUTPUT_DIR/bin/mcy"
install -m 755 mcy-dash.py "$OUTPUT_DIR/bin/mcy-dash"
cp -R dash/. "$OUTPUT_DIR/share/mcy/dash/"
cp -R scripts/. "$OUTPUT_DIR/share/mcy/scripts/"

head -1 "$OUTPUT_DIR/bin/mcy"
# smoke 用套件 python(run_component 的 PATH 沒有 stage bin)
"$STAGE_ROOT/bin/python3" "$OUTPUT_DIR/bin/mcy" --help 2>&1 | head -3 || true
