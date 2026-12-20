#!/usr/bin/env bash
# ninja — bitwuzla(meson)的後端;configure.py --bootstrap 自舉,用套件 python 執行
set -e
cd "$(prepare_src ninja)"

"$STAGE_ROOT/bin/python3" configure.py --bootstrap
mkdir -p "$LIBS_ROOT/ninja/bin"
cp ninja "$LIBS_ROOT/ninja/bin/ninja"
"$LIBS_ROOT/ninja/bin/ninja" --version
