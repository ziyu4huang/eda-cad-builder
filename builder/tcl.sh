#!/usr/bin/env bash
# tcl 8.6 — OpenSTA / OpenROAD 的 Tcl 引擎,靜態庫 → _libs/tcl
# 離線機無 tcl.h/tclsh;yosys 當年因此 ENABLE_TCL=0,OpenROAD 無法迴避。
# 靜態建置(可搬遷,無 dylib/framework 汙染);script library(init.tcl 等)
# 於 opensta.sh 複製進 stage share/tcl8.6,environment 以 TCL_LIBRARY 指位。
set -e
cd "$(prepare_src tcl)"
cd unix

./configure --prefix="$LIBS_ROOT/tcl" \
    --disable-shared \
    --enable-64bit \
    CFLAGS="-O2 -fPIC"
make -j"$NPROC" >/dev/null
make install-binaries install-libraries install-headers >/dev/null
# tclsh 別名(OpenSTA 建置期 FindMessages.tcl 以 `tclsh` 呼叫)
ln -sf tclsh8.6 "$LIBS_ROOT/tcl/bin/tclsh"

# 供套件搬遷用:script library 複製進 stage(僅在 stage 建置中存在)
if [ -n "${OUTPUT_DIR:-}" ] && [ -d "$LIBS_ROOT/tcl/lib/tcl8.6" ]; then
    mkdir -p "$OUTPUT_DIR/share"
    rm -rf "$OUTPUT_DIR/share/tcl8.6"
    cp -Rp "$LIBS_ROOT/tcl/lib/tcl8.6" "$OUTPUT_DIR/share/tcl8.6"
fi

"$LIBS_ROOT/tcl/bin/tclsh8.6" <<'EOF' || { echo "tclsh smoke 失敗" >&2; exit 1; }
puts "tcl [info patchlevel]"
EOF
