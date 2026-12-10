#!/usr/bin/env bash
# meson — bitwuzla 的建置系統(純 python;以套件 python 執行,裝到 _libs 建置期使用)
set -e
cd "$(prepare_src meson)"

mkdir -p "$LIBS_ROOT/meson/bin"
cp meson.py "$LIBS_ROOT/meson/"
cp -R mesonbuild "$LIBS_ROOT/meson/"

cat > "$LIBS_ROOT/meson/bin/meson" <<EOF
#!/bin/sh
exec "$STAGE_ROOT/bin/python3" "$LIBS_ROOT/meson/meson.py" "\$@"
EOF
chmod +x "$LIBS_ROOT/meson/bin/meson"

"$LIBS_ROOT/meson/bin/meson" --version
