#!/usr/bin/env bash
# pypkgs — 純 python 套件(amaranth/migen 及依賴、cocotb/fusesoc 生態)裝進套件
# site-packages
# sdist 安裝 = 複製套件目錄 + 寫最小 .dist-info(免 pip;離線零網路)
# 例外:
#   - setuptools:79.x 直裝(cocotb setup.py 建置工具;80+ 移除 setup.py install)
#   - cocotb:上游無 manylinux aarch64 wheel → sdist 原地編譯(setup.py install);
#     其 VPI 模組連 shared libpython(python 元件 --enable-shared 的存在理由之一)
# site-packages 路徑由套件 python 自算(prefix=/ → 隨 DESTDIR 落位、搬遷後隨 prefix 重定位)
set -e
# 來源:每個 sdist 先複製進 BUILD_DIR(維持 vendor 唯讀)
for pkg in amaranth jschon rfc3986 pyvcd jinja2 markupsafe click migen \
           find_libpython setuptools attrs six pyparsing pyyaml \
           simplesat okonomiyaki fusesoc edalize cocotb; do
    prepare_src "$pkg" >/dev/null
done

SITE_REL="$("$STAGE_ROOT/bin/python3" -c 'import sysconfig; print(sysconfig.get_path("purelib"))')"
# DESTDIR 安裝的 python 會由 argv0 推導 prefix → 可能回傳 stage 開頭的絕對路徑;
# 否則是「prefix 相對路徑」(/lib/python3.12/site-packages),與 stage 相接
case "$SITE_REL" in
    "$STAGE_ROOT"*) SITE="$SITE_REL" ;;
    /*)             SITE="$STAGE_ROOT$SITE_REL" ;;
    *)              die "pypkgs: 無法解析 site-packages 路徑($SITE_REL)" ;;
esac
mkdir -p "$SITE"
step "site-packages: $SITE"

install_pkg() { # <src-name> <import-dir> <version> [sdist-subdir]
    local name="$1" importdir="$2" ver="$3" sub="${4:-}"
    local d="$BUILD_DIR/$name"
    [ -n "$sub" ] && d="$d/$sub"
    [ -d "$d/$importdir" ] || die "pypkgs: $d/$importdir 不存在"
    rm -rf "$SITE/$importdir" "$SITE/$importdir-$ver.dist-info"
    cp -R "$d/$importdir" "$SITE/"
    mkdir -p "$SITE/$importdir-$ver.dist-info"
    cat > "$SITE/$importdir-$ver.dist-info/METADATA" <<EOF
Metadata-Version: 2.1
Name: $name
Version: $ver
EOF
}

install_pkg amaranth   amaranth   0.6.0
install_pkg jschon     jschon     0.11.1
install_pkg rfc3986    rfc3986    2.0.0 src
install_pkg pyvcd      vcd        0.4.2
install_pkg jinja2     jinja2     3.1.6 src
install_pkg markupsafe markupsafe 3.0.4 src
install_pkg click      click      8.5.1 src
install_pkg migen      migen      0.6.dev0

# ---- fusesoc 2.1 依賴鏈(全部純 python)--------------------------------------
install_pkg fusesoc     fusesoc     2.1
install_pkg edalize     edalize     0.4.1
install_pkg pyparsing   pyparsing   3.3.3
install_pkg pyyaml      yaml        6.0.4 lib
install_pkg simplesat   simplesat   0.9.2
install_pkg okonomiyaki okonomiyaki 3.0.0
install_pkg attrs       attr        26.1.0 src
install_pkg attrs       attrs       26.1.0 src
# six:單檔模組(six.py)
rm -rf "$SITE/six.py" "$SITE/six-1.17.0.dist-info"
cp "$BUILD_DIR/six/six.py" "$SITE/"
mkdir -p "$SITE/six-1.17.0.dist-info"
printf 'Metadata-Version: 2.1\nName: six\nVersion: 1.17.0\n' > "$SITE/six-1.17.0.dist-info/METADATA"
# find_libpython:cocotb runtime 依賴(定位 libpython)
install_pkg find_libpython find_libpython 0.5.1 src

# ---- setuptools(setuptools 預先複製;cocotb setup.py 需要它)----------------
# 刻意 pin 79.x:setup.py install 自 setuptools 80 起被移除;離線 legacy 建置
# (cocotb 1.9 era)需要它。wheel/bdist_wheel 不引入 — install 指令即可。
rm -rf "$SITE/setuptools" "$SITE/setuptools-79.0.1.dist-info" "$SITE/_distutils_hack"
cp -R "$BUILD_DIR/setuptools/setuptools" "$SITE/"
[ -d "$BUILD_DIR/setuptools/_distutils_hack" ] && cp -R "$BUILD_DIR/setuptools/_distutils_hack" "$SITE/"
mkdir -p "$SITE/setuptools-79.0.1.dist-info"
printf 'Metadata-Version: 2.1\nName: setuptools\nVersion: 79.0.1\n' > "$SITE/setuptools-79.0.1.dist-info/METADATA"

# ---- cocotb 1.9.2:sdist 原地編譯(setup.py install;VPI 模組連 shared libpython)
# setuptools 79 的 install 會忽略 --root(--prefix=/ 會直接寫 /lib → Read-only FS),
# 改以 --prefix=$OUTPUT_DIR 直裝:落位樹狀結構相同(output/stage 即最終打包根)
step "cocotb: sdist setup.py install(連結 shared libpython)"
(cd "$BUILD_DIR/cocotb" && "$STAGE_ROOT/bin/python3" setup.py \
    install --prefix="$OUTPUT_DIR" >/dev/null)
# setup.py install(legacy)未產出 console script → 手寫 bin/fusesoc shim
# (sby/eqy 同款手寫模式;shebang 用 env python3,搬遷後靠 PATH)
# (cocotb 1.9.2 本身不產 entry script,驗證以 vvp -m 直驅 VPI 模組)
rm -f "$OUTPUT_DIR/bin/fusesoc"
cat > "$OUTPUT_DIR/bin/fusesoc" <<'EOF'
#!/usr/bin/env python3
import sys
from fusesoc.main import main
sys.exit(main())
EOF
chmod +x "$OUTPUT_DIR/bin/fusesoc"

# 全鏈 smoke:用套件 python 直接 import
"$STAGE_ROOT/bin/python3" -c "import amaranth, migen, vcd, jinja2, markupsafe, jschon, rfc3986; print('pypkgs import OK')"
"$STAGE_ROOT/bin/python3" -c "import yaml, pyparsing, attrs, simplesat, okonomiyaki, fusesoc, edalize, six; print('fusesoc chain import OK')"
"$STAGE_ROOT/bin/python3" -c "import cocotb, find_libpython; print('cocotb import OK', cocotb.__version__)"
"$STAGE_ROOT/bin/python3" -c "from importlib.metadata import version; print('amaranth', version('amaranth'))"
