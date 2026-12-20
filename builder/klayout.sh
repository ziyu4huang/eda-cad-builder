#!/usr/bin/env bash
# builder/klayout.sh — KLayout(external repo 預建 wheel,無編譯)
#
# 來源:vendor/external/klayout(mirror;網路機以 tools/fetch-external.sh 取得,
# 離線機以 tar/bundle 搬入)。wheel 內容 = klayout.db/rdb/lib/lay/pya Python 模組
# (0.30.14;cp312 對齊套件 CPython 3.12),**不含** klayout CLI binary 與 GUI。
#
# 佈署:
#   1. external repo 的 install.sh 解 wheel 進 stage site-packages(平台自動選擇)
#   2. bin/klayout shim:`klayout -b -r script.py [-rd name=value ...]` — klayout
#      應用程式的 batch 進入點子集(ORFS 的 KLAYOUT_EXE 呼叫形態):
#      - -rd 值以「腳本全域變數」注入(klayout 應用程式同語意)
#      - `import pya` 別名到 klayout.pya 相容層
#      Ruby deck(.lydrc 內 Ruby 語法)不支援 — 該類需求需完整 klayout 應用程式
#      (docs/external-repos.md §3b 的 B5 決策點)。
set -euo pipefail

EXT="$REPO_ROOT/vendor/external/klayout"
[ -d "$EXT" ] || die "缺 vendor/external/klayout submodule — git submodule update --init vendor/external/klayout(或以 tar 搬入)"

# mirror 完整性(全檔 sha256;失敗即停,不裝半套)
(cd "$EXT" && shasum -a 256 -c --quiet MANIFEST.sha256 2>/dev/null) \
    || (cd "$EXT" && shasum -a 256 -c MANIFEST.sha256 >/dev/null)

# 1) wheel 解進 stage site-packages
bash "$EXT/install.sh" "$OUTPUT_DIR"


# 2) bin/klayout shim(python 腳本批次介面)
mkdir -p "$OUTPUT_DIR/bin"
cat > "$OUTPUT_DIR/bin/klayout" <<'EOF'
#!/usr/bin/env bash
# klayout shim — KLayout Python 模組的 batch 命令列(builder/klayout.sh 生成)
# 支援:klayout -b -r script.py [-rd name=value ...]
# 不支援:GUI、Ruby 腳本(需完整 klayout 應用程式)
# shebang 明寫 bash:rd_pairs/rest 用 array — Linux 的 /bin/sh 是 dash(die:
# "Syntax error"),macOS 的 /bin/sh 是 bash 才蒙混過;套件契約本就要求 bash
# (AGENTS.md 環境節;兩平台 /usr/bin/env bash 皆存在)
set -e
self_dir=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
top=$(dirname "$self_dir")
python="$top/bin/python3"
[ -x "$python" ] || { echo "klayout shim: 找不到 $python" >&2; exit 1; }
script=""
version=0
# shellcheck disable=SC2016  # 單引號保護 $pya/$rd 注入語意,交由 python 解析
preamble='
import sys, runpy
try:
    import klayout.pya as _pya_mod
    sys.modules.setdefault("pya", _pya_mod)   # `import pya` 別名
except ImportError:
    pass
# shim 傳參佈局:argv = script -- rd-pairs... -- 其餘參數...
_args = sys.argv[1:]
_script = _args[0]
_i1 = _args.index("--")
_i2 = _args.index("--", _i1 + 1)
_g = {}
for kv in _args[_i1 + 1:_i2]:
    k, _, v = kv.partition("=")
    _g[k] = v
_argv = _args[_i2 + 1:]
sys.argv = [_script] + _argv
runpy.run_path(_script, init_globals=_g, run_name="__main__")
'
rd_pairs=(); rest=()
while [ $# -gt 0 ]; do
    case "$1" in
        -b) ;;
        # 版本探測:variables.mk / scripts/klayout.sh 以 `klayout -v` 取版本
        # (grep 'KLayout' | cut -d ' ' -f2 → 第二欄必為版號)
        -v) version=1 ;;
        -r) [ $# -ge 2 ] || { echo "klayout shim: -r 需參數" >&2; exit 2; }
            script="$2"; shift ;;
        -rd) [ $# -ge 2 ] || { echo "klayout shim: -rd 需參數" >&2; exit 2; }
            case "$2" in *=*) rd_pairs+=("$2");; *) echo "klayout shim: -rd 須為 name=value(得「$2」)" >&2; exit 2;; esac
            shift ;;
        # -zz(batch 無 GUI)/ -nc(免確認對話)等應用程式旗標:吞掉不轉發
        -zz|-nc) ;;
        *) rest+=("$1") ;;
    esac
    shift
done
if [ "$version" = 1 ]; then
    echo "KLayout @KLAYOUT_VER@ (python-module shim; no GUI)"
    [ -n "$script" ] || exit 0
fi
[ -n "$script" ] || { echo "klayout shim: 缺 -r <script>(支援:-b -v -r <py> -rd k=v;-zz/-nc 忽略)" >&2; exit 2; }
case "$script" in
    *.py|*.lym) ;;
    *) echo "klayout shim: 僅支援 python 腳本(.py/.lym);「$script」屬完整 klayout 應用程式的腳本型別(Ruby deck 等)" >&2; exit 2 ;;
esac
exec "$python" -c "$preamble" "$script" -- "${rd_pairs[@]}" -- "${rest[@]}"
EOF
# 版號烤入(mirror 不隨套件搬遷;VERSION 只是資料)
KLAYOUT_VER="$(sed -n 's/^klayout_version=//p' "$EXT/VERSION")"
sed_i "s|@KLAYOUT_VER@|$KLAYOUT_VER|" "$OUTPUT_DIR/bin/klayout"
chmod +x "$OUTPUT_DIR/bin/klayout"

# --- smoke:模組載入 + GDS 寫讀 roundtrip(離線自含)---
"$STAGE_ROOT/bin/python3" - <<'PYEOF'
import sys
import klayout.db as db

ly = db.Layout()
ly.dbu = 0.001
top = ly.create_cell("TOP")
l1 = ly.layer(1, 0)
top.shapes(l1).insert(db.Box(0, 0, 1000, 2000))
top.shapes(l1).insert(db.Box(2000, 0, 3000, 2000))
ly.write("/tmp/klayout-smoke.gds")

ly2 = db.Layout()
ly2.read("/tmp/klayout-smoke.gds")
t = ly2.top_cell()
assert t.name == "TOP"
assert t.shapes(ly2.layer(1, 0)).size() == 2, "GDS roundtrip box 數不符"
assert ly2.dbu == 0.001
print("klayout smoke OK: GDS roundtrip, klayout.db", end=" ")
import klayout
print("(module version", getattr(klayout, "__version__", "?"), ")")
PYEOF
rm -f /tmp/klayout-smoke.gds

# shim 端到端:-r 腳本 + -rd 全域注入(與 ORFS 呼叫形態同構)
cat > "$BUILD_DIR/shim_probe.py" <<'PYEOF'
import pya  # shim 應提供 pya 別名
assert IN == "a.gds", f"-rd 注入失敗: IN={IN!r}"
ly = pya.Layout()
ly.dbu = 0.001
c = ly.create_cell("PROBE")
c.shapes(pya.LayerInfo(1, 0)).insert(pya.Box(0, 0, 500, 500))
assert ly.top_cell().name == "PROBE" and IN == "a.gds"
print("klayout shim OK: -rd 注入 + pya 別名 + pya API")
PYEOF
"$OUTPUT_DIR/bin/klayout" -b -r "$BUILD_DIR/shim_probe.py" -rd IN=a.gds -rd OUT=b.gds
# -v 版本探測(ORFS variables.mk / scripts/klayout.sh 的探測形態;第二欄必為版號)
"$OUTPUT_DIR/bin/klayout" -v | grep -q '^KLayout [0-9]' || die "klayout shim -v 探測失敗"


# 2b) klayout CLI 本體(B5;mirror 有 cli/<os>-<arch>/ 時取代 shim — 真本體支援
#     Ruby DSL deck(.lydrc/.lylvs)與完整 batch 面;無 binary 時維持 shim(python
#     腳本面)。來源 = 源建(Qt+ruby+libgit2 全建,見 docs/external-repos.md §3b-1)
CLI_DIR="$EXT/cli/$(uname -s | tr '[:upper:]' '[:lower:]')-$(uname -m)"
if [ -d "$CLI_DIR/bin" ] && [ -f "$CLI_DIR/bin/klayout" ]; then
    step "klayout CLI binary(mirror $CLI_DIR → stage;取代 shim)"
    # 佈署面:rpath = @loader_path/../lib → libklayout_* 進 stage/lib,klayout
    # 本體 + strm* + db_plugins 進 stage/bin。brew qt/ruby/libgit2 = 機器級前提
    # (darwin;linux 由容器內同名全建,見 docs/external-repos.md §3b-1)
    cp -Rp "$CLI_DIR"/lib/libklayout_*.dylib* "$OUTPUT_DIR/lib/"   # 布局 v2:dylib 在鏡像 lib/
    # 鏡像自含布局:bin/klayout = wrapper(bin/klayout.real = 真本體)→ 兩份都進
    # stage(bin/wrapper 的 ../lib 與 stage 佈署面一致;PYTHONHOME 走 stage 慣例)
    cp -Rp "$CLI_DIR"/bin/klayout "$OUTPUT_DIR/bin/"
    if [ -f "$CLI_DIR"/bin/klayout.real ]; then
        cp -Rp "$CLI_DIR"/bin/klayout.real "$OUTPUT_DIR/bin/"
    fi
    cp -Rp "$CLI_DIR"/bin/db_plugins "$OUTPUT_DIR/bin/"
    # strm* 轉換工具(裸 install name,未經 @rpath 修整)= 選配;在才裝
    for st in "$CLI_DIR"/bin/strm*; do [ -e "$st" ] && cp -Rp "$st" "$OUTPUT_DIR/bin/"; done 2>/dev/null || true
else
    step "klayout CLI binary(mirror 無 cli/ — 維持 python shim;Ruby deck 面不可用)"
fi

step "klayout 完成(wheel + CLI binary 或 shim;見上方 step 行)"
