#!/usr/bin/env bash
# pypkgs — 純 python 套件(amaranth/migen 及依賴)裝進套件 site-packages
# sdist 安裝 = 複製套件目錄 + 寫最小 .dist-info(免 pip/setuptools;離線零網路)
# site-packages 路徑由套件 python 自算(prefix=/ → 隨 DESTDIR 落位、搬遷後隨 prefix 重定位)
set -e
# 來源:每個 sdist 先複製進 BUILD_DIR(維持 vendor 唯讀)
for pkg in amaranth jschon rfc3986 pyvcd jinja2 markupsafe click migen; do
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

# 全鏈 smoke:用套件 python 直接 import
"$STAGE_ROOT/bin/python3" -c "import amaranth, migen, vcd, jinja2, markupsafe, jschon, rfc3986; print('pypkgs import OK')"
"$STAGE_ROOT/bin/python3" -c "from importlib.metadata import version; print('amaranth', version('amaranth'))"
