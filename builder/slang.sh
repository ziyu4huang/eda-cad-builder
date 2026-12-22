#!/usr/bin/env bash
# slang — SystemVerilog 編譯器前端(Driver + 函式庫 + pyslang;pin v11.0:
# RTL-BenchLS 的開源評分路線精確要求 pyslang==11.0.0,同源同時產出 CLI 與 python 模組)
#
# yosys v0.71 內建的 sv-elab(read_slang,slang 核心 v12.1)只做綜合前端;這裡的
# 獨立 slang 另外提供完整 driver(lint / elaboration / --ast-json)與 pyslang API。
#
# 第三方依賴一律離線:上游 external/CMakeLists.txt 與 bindings/ 以 FetchContent 抓
# fmt 12.1.0、pybind11 v3.0.4(另有 mimalloc / cpptrace / Catch2)。前兩者以 CMake 標準
# 覆寫 FETCHCONTENT_SOURCE_DIR_<NAME> 指向 vendor/src(不改上游源碼);後三者由選項關閉
# (mimalloc 本就與 python binding 不相容 → SLANG_INCLUDE_PYLIB 時上游自己關掉;
# 分配器改用系統 malloc)。
set -e
cd "$(prepare_src slang)"

export PATH="$STAGE_ROOT/bin:$PATH"

# Python:interpreter(syntax_gen.py 生成 binding)+ Development.Module(pybind11 標頭
# 與 libpython)。一律指 stage 的 python — 不得解析到系統 / brew python(標頭與
# libpython 版本錯配時,模組在 stage python 下 import 即炸)
PY="$STAGE_ROOT/bin/python3"
[ -x "$PY" ] || { echo "slang: 缺 stage python($PY)— slang 排在 python 之後建置"; exit 1; }
PYINC="$("$PY" -c 'import sysconfig; print(sysconfig.get_paths()["include"])')"
[ -f "$PYINC/Python.h" ] || { echo "slang: stage python 標頭不在預期位置:$PYINC"; exit 1; }

# ⚠️ configure 的 prefix 不能給 "/":CMake 4 的 GNUInstallDirs 對 prefix=/ 有特例,相對安裝
# 路徑會被加 usr/ 前綴 → DESTDIR 佈局變 stage/usr/bin(與 yosys 同坑,2026-12-20 實證)。
# 用 /usr configure、install 期以 --prefix / 折回 stage 根
cmake -B build \
    -DCMAKE_BUILD_TYPE=Release \
    -DCMAKE_INSTALL_PREFIX=/usr \
    -DSLANG_INCLUDE_TESTS=OFF \
    -DSLANG_INCLUDE_DOCS=OFF \
    -DSLANG_USE_MIMALLOC=OFF \
    -DSLANG_USE_CPPTRACE=OFF \
    -DSLANG_INCLUDE_PYLIB=ON \
    -DFETCHCONTENT_FULLY_DISCONNECTED=ON \
    -DFETCHCONTENT_SOURCE_DIR_FMT="$SRC_DIR/fmt" \
    -DFETCHCONTENT_SOURCE_DIR_PYBIND11="$SRC_DIR/pybind11" \
    -DPython_EXECUTABLE="$PY" \
    -DPython_INCLUDE_DIR="$PYINC"

cmake --build build --parallel "$NPROC"

# 裝 CLI。明確列組件、**不跑 pylib 組件**:上游 pylib 的安裝步驟
# (bindings/generate_stubs.cmake)在缺 pybind11-stubgen 時會 pip install(觸網,違反
# 離線契約),且模組裝在 prefix 根目錄(是給 wheel 打包用的佈局)。type stubs(.pyi)
# = 可選的開發便利,不在離線契約內 → 模組改由下面手動排進 site-packages。
# 只裝執行期組件(bin/slang)。不裝 slang_Development:標頭 + 靜態庫 + 內含的 fmt 是給
# 「下游以 C++ 連結 libslang」的開發面,本 repo 沒有消費者;pyslang 模組已靜態連結進去
DESTDIR="$OUTPUT_DIR" cmake --install build --component slang_Runtime --prefix / > install-runtime.log 2>&1

# pyslang:build 樹的模組檔 + 上游套件的 __init__.py / py.typed → site-packages/pyslang/
SITE="$("$PY" -c 'import sysconfig; print(sysconfig.get_paths()["purelib"])')"
SITE_REL="${SITE#"$STAGE_ROOT/"}"        # 去前綴要連斜線一起          # stage 內相對路徑(lib/python3.x/site-packages)
[ -n "$SITE_REL" ] && [ -d "$STAGE_ROOT/$SITE_REL" ] || { echo "slang: site-packages 不在 stage 內:$SITE"; exit 1; }
# python 模組檔名恆為 .so(不用 SHARED_EXT — macOS 上 pybind11 模組也是 .so,不是 .dylib);
# 輸出在 build/lib/(CMAKE_LIBRARY_OUTPUT_DIRECTORY);Debian/Ubuntu multiarch 的 python 另加
# 一層 platlibdir(build/lib/aarch64-linux-gnu/ — 2026-12-21 Linux 冷建置實證,darwin 是平的)
# → 找兩層。教訓:只在一個平台驗過的路徑假設,寫進 pitfall 時要標 verified-on。
MOD="$(find build/lib -maxdepth 2 -name 'pyslang.*' -type f 2>/dev/null | head -1)"
[ -n "$MOD" ] || { echo "slang: build 樹找不到 pyslang 模組(上游輸出佈局變了)"; exit 1; }
mkdir -p "$STAGE_ROOT/$SITE_REL/pyslang"
cp "$MOD" "$STAGE_ROOT/$SITE_REL/pyslang/"
cp pyslang/pyslang/__init__.py pyslang/pyslang/py.typed "$STAGE_ROOT/$SITE_REL/pyslang/"

# 裝齊檢查 + 行為驗證(不只看檔案在不在):輸出寫檔再判定(鐵則 5)
#  (1) CLI 對 SV 原始碼做 elaboration 並輸出 AST JSON,且乾淨範例零診斷
#  (2) pyslang 在 stage python 下可 import、版本對上 pin、語法樹可建
SMOKE="$BUILD_DIR/slang/_smoke.sv"
cat > "$SMOKE" <<'EOF'
module counter(input logic clk, rst_n, en, output logic [7:0] cnt);
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) cnt <= '0; else if (en) cnt <= cnt + 8'd1;
endmodule
EOF
"$OUTPUT_DIR/bin/slang" "$SMOKE" --ast-json _smoke.ast.json > _smoke.out 2> _smoke.err
rc=$?
cat _smoke.out _smoke.err
grep -q '"kind": "Instance' _smoke.ast.json || { echo "slang: --ast-json 輸出不含 elaboration 後的 instance"; exit 1; }
[ "$rc" -eq 0 ] || { echo "slang: driver rc=$rc"; exit 1; }
if grep -qE "error|warning" _smoke.err; then echo "slang: 乾淨範例竟有診斷"; exit 1; fi

cat > _pyslang_check.py <<'PYEOF'
import os, sys
import pyslang
v = getattr(pyslang, "__version__", None) or getattr(pyslang.pyslang, "__version__", None)
assert v and v.startswith("11.0"), "pyslang 版本不是 11.0.x:%r" % (v,)
tree = pyslang.syntax.SyntaxTree.fromFile(os.environ["SLANG_SMOKE_SV"])   # API 在 pyslang.{syntax,ast,…} 命名空間下
assert tree is not None
print("pyslang", v, sys.executable, "ok; root kind:", str(tree.root.kind))
PYEOF
export SLANG_SMOKE_SV="$SMOKE"
( cd "$STAGE_ROOT/$SITE_REL" && "$PY" "$BUILD_DIR/slang/_pyslang_check.py" ) > _pyslang.out 2>&1
rc=$?
cat _pyslang.out
[ "$rc" -eq 0 ] || { echo "slang: pyslang 行為驗證失敗(rc=$rc)"; exit 1; }

# 清建置期暫存(不得進 stage)
rm -f _smoke.sv _smoke.out _smoke.ast.json _smoke.err _pyslang.out _pyslang_check.py
echo "slang: bin/slang + site-packages/pyslang 裝齊"
