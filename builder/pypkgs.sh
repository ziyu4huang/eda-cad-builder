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
           simplesat okonomiyaki fusesoc edalize cocotb absl-py pyprotobuf \
           numpy cython; do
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

# ---- XLS 建置期產生器依賴(delay/area lookup .cc 生成;見 builder/xls.sh)------
# absl-py:xls 產生器腳本(absl.flags/app)。import 目錄 = absl
install_pkg absl-py     absl        2.1.0
# python-protobuf runtime:sdist 本身即純 python(google/ 命名空間);跑 generate_*
# 時以 PROTOCOL_BUFFERS_PYTHON_IMPLEMENTATION=python(無 upb C ext)
install_pkg pyprotobuf  google      6.31.1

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
rm -rf "$SITE/setuptools" "$SITE/setuptools-79.0.1.dist-info" "$SITE/_distutils_hack" \
       "$SITE/pkg_resources"
cp -R "$BUILD_DIR/setuptools/setuptools" "$SITE/"
[ -d "$BUILD_DIR/setuptools/_distutils_hack" ] && cp -R "$BUILD_DIR/setuptools/_distutils_hack" "$SITE/"
# pkg_resources:numpy.distutils → setuptools.command.easy_install 的依賴(sdist
# 裡是獨立頂層目錄,setup.py install 會一併裝;複製式安裝手補)
[ -d "$BUILD_DIR/setuptools/pkg_resources" ] && cp -R "$BUILD_DIR/setuptools/pkg_resources" "$SITE/"
# distutils shim 的 .pth(setup.py install 會生成;sdist 複製式安裝要手補) —
# py3.12 無 stdlib distutils,numpy 1.26 setup.py 的 `from distutils.errors …`
# 靠這個 shim(_distutils_hack)供應
printf "import os; var = 'SETUPTOOLS_USE_DISTUTILS'; enabled = os.environ.get(var, 'local') == 'local'; enabled and __import__('_distutils_hack').add_shim();\n" \
    > "$SITE/distutils-precedence.pth"
mkdir -p "$SITE/setuptools-79.0.1.dist-info"
printf 'Metadata-Version: 2.1\nName: setuptools\nVersion: 79.0.1\n' > "$SITE/setuptools-79.0.1.dist-info/METADATA"
# dist-info 補完:複製式安裝原本只留 METADATA → setuptools 的 distutils.commands
# 註冊(egg_info/bdist_wheel/build_ext…)靠 entry_points.txt,缺了它任何
# PEP 517 build_meta 建置都炸「invalid command 'egg_info'」(direct setup.py
# install 不走這條查表路,所以 cocotb 1.9 一直沒現形)。從 sdist 的 egg-info
# 補回(entry_points/PKG-INFO/requires/top_level;RECORD/INSTALLER 是 pip 面
# 檔,複製式安裝無 pip,不需要)。
for f in "$BUILD_DIR/setuptools"/setuptools.egg-info/*; do
    if [ -f "$f" ]; then cp -p "$f" "$SITE/setuptools-79.0.1.dist-info/"; fi
done

# ---- XLS 建置期 numpy:estimator model 載入即擬合(np/nnls)→ sdist 原地編譯 ----
# 1.26.4 setup.py 路線(numpy.distutils 自帶,免外部 BLAS;C ext 不 link libpython)
# numpy setup.py 先 import distutils 才 import setuptools → 以 -c 先載 setuptools
# (distutils shim 由 setuptools 的 _distutils_hack .pth 啟用,見上段)
step "cython: sdist setup.py install(numpy 1.26 generate_cython 需要)"
(cd "$BUILD_DIR/cython" && "$STAGE_ROOT/bin/python3" setup.py \
    install --prefix="$OUTPUT_DIR" >/dev/null)

step "numpy: sdist setup.py install(estimator 擬合用)"
# setuptools >= 74 的 local distutils 已移除 msvc* 模組;numpy 1.26 的
# numpy.distutils 三處無條件 import 會炸 — darwin/linux 的 gcc/clang 建置
# 根本用不到,一律 stub 成 no-op / object 基底
"$STAGE_ROOT/bin/python3" - "$BUILD_DIR/numpy" <<'PYEOF'
import pathlib, sys
root = pathlib.Path(sys.argv[1])
edits = {
    'numpy/distutils/mingw32ccompiler.py': [(
        'from distutils.msvccompiler import get_build_version as get_build_msvc_version',
        'try:\n'
        '    from distutils.msvccompiler import get_build_version as get_build_msvc_version\n'
        'except ImportError:  # setuptools>=74 的 distutils 已移除;非 MSVC 建置用不到\n'
        '    def get_build_msvc_version():\n'
        '        return 0.0\n')],
    'numpy/distutils/msvccompiler.py': [(
        'from distutils.msvccompiler import MSVCCompiler as _MSVCCompiler',
        'try:\n'
        '    from distutils.msvccompiler import MSVCCompiler as _MSVCCompiler\n'
        'except ImportError:  # 非 MSVC 建置不會實體化此類 → object 基底即可\n'
        '    _MSVCCompiler = object\n')],
    'numpy/distutils/msvc9compiler.py': [(
        'from distutils.msvc9compiler import MSVCCompiler as _MSVCCompiler',
        'try:\n'
        '    from distutils.msvc9compiler import MSVCCompiler as _MSVCCompiler\n'
        'except ImportError:  # 非 MSVC 建置不會實體化此類 → object 基底即可\n'
        '    _MSVCCompiler = object\n')],
}
for rel, pairs in edits.items():
    p = root / rel
    s = p.read_text()
    for old, new in pairs:
        assert old in s, f'{rel}: pattern not found'
        s = s.replace(old, new)
    p.write_text(s)
print('numpy msvc stubs applied')
PYEOF
(cd "$BUILD_DIR/numpy" && "$STAGE_ROOT/bin/python3" -c \
    "import sys, os; sys.argv = ['setup.py', 'build']; \
     import setuptools; import distutils; \
     globals()['__file__'] = os.path.abspath('setup.py'); \
     exec(compile(open('setup.py').read(), 'setup.py', 'exec'))" >/dev/null)
# 新 setuptools 的 install 在 numpy.distutils 的 scripts copy 上會炸
# (cannot copy tree build/scripts.*)→ 繞過 install:手動複製 build 產物
# (pipefail 防禦同上:`|| true` 防 glob 無匹配的無聲死;此處 glob 理論必匹配,
#  但 numpy build 失敗時的錯誤路徑不該死在賦值行)
NUMPY_LIB="$(ls -d "$BUILD_DIR/numpy/build/lib."* 2>/dev/null | head -1 || true)"
[ -n "$NUMPY_LIB" ] || { echo "pypkgs: numpy build 產物目錄不存在(build/lib.*)" >&2; exit 1; }
rm -rf "$SITE/numpy"
cp -R "$NUMPY_LIB/numpy" "$SITE/"
# f2py script(install command 會裝的東西;手補 + env python3 契約)
rm -f "$OUTPUT_DIR/bin/f2py"
printf '#!/usr/bin/env python3\nimport sys\nfrom numpy.f2py.f2py2e import run_main\nsys.exit(run_main())\n' > "$OUTPUT_DIR/bin/f2py"
chmod +x "$OUTPUT_DIR/bin/f2py"

# ---- cocotb 1.9.2:sdist 原地編譯(setup.py install;VPI 模組連 shared libpython)
# setuptools 79 的 install 會忽略 --root(--prefix=/ 會直接寫 /lib → Read-only FS),
# 改以 --prefix=$OUTPUT_DIR 直裝:落位樹狀結構相同(output/stage 即最終打包根)
# ⚠️ legacy install 預設走 **egg** 模式:2026-12-14 darwin 全量冷建首測現形 —
# site-packages 只落 cocotb-1.9.2-py3.12-macosx-….egg/,無平鋪 cocotb/ →
# verify.sh 的 vvp -M "$SITE/cocotb/libs" 找不到 libcocotbvpi_icarus.vpi(cocotb
# e2e + SERV e2e 兩閘紅);暖樹時代靠 12-10 打包期的舊平鋪殘留蒙混。補
# --single-version-externally-managed 強制平鋪直裝(該旗標必配 --record)
step "cocotb: sdist setup.py install(連結 shared libpython;平鋪非 egg)"
(cd "$BUILD_DIR/cocotb" && "$STAGE_ROOT/bin/python3" setup.py \
    install --prefix="$OUTPUT_DIR" \
    --single-version-externally-managed --record=/dev/null >/dev/null)
# 縱深防禦:若未來 setuptools 行為回退、install 又落 .egg 目錄(2026-12-14 兩樹
# 各自實證的雷 — darwin 冷建斷 VPI、u22gcc13 標準樹同型,見 docs/pitfalls.md),
# 補 site 層相容連結兜住 -M "$SITE/cocotb/libs";平鋪直裝成功時此段自然 no-op
# ⚠️ 管線收尾必須 `|| true`:common.sh 的 pipefail 之下,平鋪路徑(無 .egg)會讓
# `ls -d` glob 無匹配 → rc=2 → 賦值 rc=2 → set -e **無聲死**(ls 的 stderr 已被
# 2>/dev/null 棄;2026-12-14 linux 冷建 pypkgs 82s 死、trace 尾停在 egg_dir=
# 賦值 — bash -x 實錄)。同型:下方 NUMPY_LIB 的 `ls -d …* | head -1`
egg_dir="$(ls -d "$SITE"/cocotb-*.egg 2>/dev/null | head -1 || true)"
if [ -n "$egg_dir" ] && [ ! -e "$SITE/cocotb" ]; then
    ln -s "$(basename "$egg_dir")/cocotb" "$SITE/cocotb"
fi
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
"$STAGE_ROOT/bin/python3" -c "import absl, google.protobuf; print('xls codegen deps import OK')"
"$STAGE_ROOT/bin/python3" -c "import Cython, numpy; print('cython+numpy import OK', numpy.__version__)"
"$STAGE_ROOT/bin/python3" -c "from importlib.metadata import version; print('amaranth', version('amaranth'))"
