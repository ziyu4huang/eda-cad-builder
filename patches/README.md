# patches/ — 上游差異面的標準化組織

> 原則:**vendor 樹保持 pristine(slim 基準 = 上游原樣 − vendor.sh trim);一切對上游的
> 語意修改都要「可重放、集中宣告、順序顯式」**,讓上游升級 = 換 pin + patch 系列 rebase
> 重放,而不是考古 builder 腳本與 git 歷史。

## 慣例

- **位置與命名**:`patches/<comp>/NNNN-<desc>.patch` — 目錄名 = 組件名(builder 名);
  `NNNN` 序號 = 套用順序(檔名字典序),升級重放時依此序。
- **標頭格式**:`--- a/<路徑>` / `+++ b/<路徑>`,相對於組件樹根;新增檔用 `--- /dev/null`。
  **不得含絕對路徑或本機帳號名**(`diff -u dir1 dir2` 會把兩端完整路徑寫進標頭 — 產生後要改寫;
  2026-12-20 z3 首版即中招,雖靠 `---` 行仍可套用,但脆弱且外洩本機資訊)。
- **套用方式**:builder/*.sh 以 glob 迴圈套用(範式;**帶 `-E`** — macOS 的 BSD `patch` 對刪檔
  patch 只留 0-byte 檔案,GNU `patch` 會移除,`-E` 兩平台統一成移除):
  ```bash
  for p in "$PATCHES_DIR"/<comp>/*.patch; do patch -d "$src" -p1 -E < "$p"; done
  ```
  新增 patch 不用改 builder;**base = vendor/src/<comp> slim 基準樹**(不是上游 tag —
  trim 已由 vendor.sh 定義,patch 疊在其上)。
- **可重放驗證**:`tools/patch-replay.sh [--check-all | <comp>]` 在基準樹上乾跑全系列;
  `tools/audit-offline.sh` 已整合(升級上游的先決檢查,失配 = 紅燈不准升級)。
- **跨組件 patch**:被改的來源與套用它的 builder 不同名時(例:`patches/numpy/` 由
  `builder/pypkgs.sh` 套用),目錄名仍取**來源名**(重放基準 = `vendor/src/<來源>`),builder 用
  `patch -d <該來源的建置副本>` 明確指定目標;unit 映射改反查「來源清單含該名的組件」。
- **映射**:build.sh `--check` / plan-tests.sh 以「目錄名 = 組件名」直配 unit —
  新增組件系列零映射維護;組件名不在 components.tsv = 孤兒系列紅燈。

## 上游升級(rebase)流程

1. `VENDOR_FORCE=1 tools/vendor.sh`(重抓新版 + 重跑 slim)— 或 `tools/fetch-external.sh`
   (external submodule 面)。
2. `tools/patch-replay.sh <comp>`:對新版基準樹乾跑 patch 系列;衝突者比照檔內 note
   重做 → 新版 patch 或刪除(上游已修)。
3. 重生依 pin 的配套:`builder/xls-cmake/`(重跑 `tools/gen_xls_cmake.py`;**PRUNE_TARGETS
   與 `patches/xls/0001-grpc-cut.patch` 是同一剪除決策的兩面,必須同步**)、yosys 的
   abc `.gitcommit`(builder/yosys.sh,綁 yosys pin)。
4. 建置 → `tools/verify.sh` 全綠 → `tools/regression.sh` 兩平台對照 baseline → commit
   (pin + patches 一起)。

## 三種上游差異形態(邊界)

| 形態 | 表達方式 | 適用 | 例 |
|---|---|---|---|
| **靜態 patch** | 本目錄 `NNNN-*.patch` | 逐處的、非機械的源碼修改 | 本目錄 20 檔 |
| **機械全樹改寫** | builder 內確定性腳本段(如 xls 的 `perl -pi` MutexLock 改寫) | 可用一條規則套全樹的改寫 — 腳本比 patch 好:上游新版重跑自動適配新檔 | builder/xls.sh:37-40、builder/z3.sh 的 `sed -i` include 改寫、pypkgs numpy stub、cocotb2-variant pyproject 改寫 |
| **(b′) install 後修正** | builder 的 install 段 | 作用在 configure/生成物上(內容含建置機狀態,無法 patch 化)| verilator verilated.mk、iverilog vvp.conf、icebox_vlog、magic wrapper、各 `.pc` |

判定原則:改的是「上游源碼內容」→ 形態 1 或 2;改的是「建置/安裝產物」→ 形態 3。
**尚未物化的已知項**(第二階段工程,現狀 = builder inline,語意上屬形態 1):
prjtrellis version.cpp 預置(生成物預置,近形態 3)。(magic 的 makedbh shebang 已判定為
形態 3:目標是 configure 生成物且值含安裝路徑 — 不做 patch,2026-12-20)

## 現有系列(逐條理由)

### cmake(1)
- `0001-slim-tree.patch`:頂層 CMakeLists 對 Tests//Auxiliary/ 加 EXISTS guard —
  兩目錄不進 repo(vendor.sh slim),無條件引用會炸(configure_file(Tests/.NoDartCoverage)
  在 if(BUILD_TESTING) 之外)。

### lemon(3;BCR coin-or-lemon 1.3.1.bcr.1 官方修補 + 我們的 cmake4 相容)
- `0001-main.patch`:BCR demo includes 修補。
- `0002-allocator.patch`:macOS libc++ allocator 問題(與 OpenROAD Bazel 建置同一組)。
- `0003-cmake4-compat.patch`:移除 CMP0048 OLD 行為(lemon 的 project() 無 VERSION,
  NEW 行為等價)。

### openroad(7)
- `0001/0002-skip-syn-*`:syn 模組(slang 綜合前端)剪除 — CMake 與 C++ 引用
  (src/OpenRoad.cc、include/ord/OpenRoad.hh);綜合由 suite 內 yosys 提供。
- `0003-system-opensta-includes.patch`:USE_SYSTEM_OPENSTA 分支補 Eigen/tcl 的
  interface include(上游未覆測的路徑)。
- `0004-yaml-cpp-namespaced.patch`:3dblox 裸名 yaml-cpp 在 vendored 安裝路徑不命中
  (上游靠 /usr/local 預設搜尋)→ namespaced imported target 讓 INTERFACE include 傳播。
- `0005-gui-opengl-optional.patch`:OpenGL 只在 BUILD_GUI=ON 才找(離線 Linux 不一定
  有 GL dev)。
- `0006-gui-relative-install.patch`:icon/desktop 安裝改相對路徑(prefix=/ + DESTDIR 下
  絕對路徑被判 network path)。
- `0007-optional-python3.patch`:Python3 Development 改非 REQUIRED(BUILD_PYTHON=OFF
  不用;自含套件無系統 python-dev)。

### ortools(1)
- `0001-protobuf-config-mode.patch`:ortoolsConfig 強制 stock FindProtobuf(module
  mode)— module 建的 target 沒帶 utf8_range 傳遞,openroad 連結缺 `_utf8_range_*`
  符號 → 一律 CONFIG mode(我們的 protobuf 是 CMake 安裝)。

### boost(1)
- `0001-remove-histogram-build-jam.patch`:刪除 `libs/histogram/build.jam` — 它用到
  b2 5.2 的 `<local-visibility>` feature,tarball 自帶的 `tools/build` 不支援 → 剔除該庫的
  建置宣告(suite 也不需要 histogram)。升級 boost 時:上游若已自帶支援的 b2 或移除
  histogram,本 patch 可刪。
- builder 另有 install 後修正(**不做 patch**,形態 3):boost-install 生成的 cmake config
  對 zlib / bz2 寫裸名,改成 vendored 靜態庫路徑。

### yosys(1)
- `0001-autotest-mkdir-lock.patch`:`tests/tools/autotest.sh` 的並行鎖可攜化 — 上游用
  bash4 的 `exec {lock}<…` + util-linux `flock`,macOS 兩者皆無(darwin bash 3.2 報
  `exec: {lock}: not found`,8 個 .v suite 全炸)。改成 mkdir 原子鎖;語意等價(同樣序列化
  cmp_tbdata 編譯),已知差異 = 輪詢而非阻塞、鎖內編譯失敗也解鎖。regression.sh 跑的是
  `_builds` 的建置樹,所以 patch 必須套在建置副本上(2026-12-20 自 builder 的 python
  heredoc 物化;與 heredoc 建出的檔逐位元組相同)。
- 另有 builder 內**生成值預置**(不做 patch):`abc/.gitcommit` 寫入 v0.71 pin 的 abc
  gitlink sha — 內容隨 pin 變動,patch 化會把 pin 烤進 diff,升級必衝突。

### z3(1)
- `0001-std-format-compat.patch`:`<format>` 相容層 — gcc 11 裸機 Linux 必炸(libstdc++ 13
  起才有 `<format>`;z3 5.5.0 在 6 個 `src/ast/*.cpp` 直接 `#include <format>` +
  `std::format`)。新增 `src/util/std_format_compat.h`:有真 `<format>`(macOS clang /
  gcc 13+)時原封轉入,行為不變;沒有時以 header-only fmt 11 在 `namespace std` 補
  `using fmt::format`(呼叫端參數全為 unsigned / int / std::string / const char*,fmt 原生
  支援);6 檔的 include 改成 `"util/std_format_compat.h"`。
- builder 另保留兩段(**不做 patch**):fmt 佈置(移除上游 `src/util/fmt` 後從 vendored
  spdlog 複製 bundled fmt — 內容來自另一組件,patch 無法表達)與一條 grep 斷言(擋上游
  新版新增含 `<format>` 的檔;出現時把該檔併進本 patch)。
- 升級 z3 時:patch 只涵蓋已知 6 檔;上游若換到 libstdc++ 13+ 才建置,整個系列可刪。

### numpy(1;跨組件 — 由 pypkgs 套用)
- `0001-distutils-msvc-import-stub.patch`:numpy 1.26 的 `numpy.distutils` 對 setuptools
  已移除的 msvc 模組做無條件 import(setuptools >= 74 的 local distutils 刪掉 msvc* 類別)
  → `mingw32ccompiler.py` / `msvccompiler.py` / `msvc9compiler.py` 三處改成
  `try / except ImportError` 後 stub。darwin / linux 的 gcc / clang 建置不會實體化這些
  類別,語義等價。`builder/pypkgs.sh` 以 `-d "$BUILD_DIR/numpy"` 套用。
- 升級 numpy 時:上游 2.x 已移除 `numpy.distutils`,屆時整個系列可刪。

### xls(8;升級 XLS = 全系列重放,衝突比照檔內 note 重做)
- `0001-grpc-cut.patch`:剪除 `xls/synthesis/yosys/yosys_synthesis_service` 的 grpc
  服務面(上游 opt/codegen 的 FDO 迭代鏈會拉進 grpc + boringssl 依賴面;實際只用
  in-process RunSynthesis/RunNextPNR/RunSTA 純 subprocess)。⚠ 與
  `tools/gen_xls_cmake.py` 的 PRUNE_TARGETS **必須同步**(同一剪除決策)。
- `0002-abseil-compat.patch`:vendored abseil 20250512(開鏈時 pin)與 XLS pin
  (上游配 20260107)的 API 相容;目前 `absl::MutexLock` reference 建構子一處,
  之後撞到就續補同一檔。**升 abseil 會迫使 protobuf→ortools→openroad 整條鏈重編,
  改 XLS 端呼叫處一行式便宜得多**。
- `0003-statusor-ref.patch`:`StatusOr<const std::vector<Node*>&>`(abseil 2026 新
  API)→ owned `StatusOr<std::vector<Node*>>`(多一次 vector copy)。
- `0004-strong-ordering.patch`:`std::strong_ordering` → `absl::strong_ordering`
  (20250512 的 btree static_assert 不接受 std ordering)。
- `0005-subprocess-linux-only.patch`:`xls/common/subprocess.cc` 上游 Linux-only
  target(memfd);macOS 加 guard,helper fd 路徑回 InternalError。
- `0006-gcc13-ctad.patch`:宣告參數位置 `IrAnnotatorRef(annotate)` 被 gcc parse 成
  placeholder 宣告(most-vexing-parse;clang 走 CTAD)→ 外層加括號。
- `0007-inclass-specialization.patch`:`ZipVisitor::MatchContent` in-class explicit
  specialization(標準不允許;clang 擴充、gcc 拒收)→ 單一 template + `if constexpr`。
- `0008-inclass-ctor-name.patch`:`LazyDagCache<Key, Value>(...)` in-class 宣告器帶
  模板實參(標準要求 injected-class-name)→ 改 `LazyDagCache(...)`。
- 另有 builder 內**機械改寫**(非 patch):`absl::MutexLock x(...)` 裸識別子全樹改
  取址(0002 的機械面,覆蓋全 xls 樹;上游新版重跑自動適配)。

## 本目錄的非 patch 檔案

- `README.md`:本檔。
- `environment`:**執行期契約**(套件啟動 shell script,自上游 oss-cad-suite-build
  精簡;PATH/LD_LIBRARY_PATH)— 唯一非 patch 檔例外,build.sh 映射特判記 H。

## fixture-only patch(另一支慣例)

`tests/serv/` 快照含 2 個 patch(timescale 17 檔、iverilog 前向宣告),**烤入 committed
快照**、檔內註記標記(對照 `vendor/src/serv/rtl/` 同段可核對);更新快照時手工重套,
見 `tests/serv/README.md` 與 AGENTS.md 動線 D。benchmark 來源的 per-題修正(如 RTLLM
拒收題 TB 相容性)若落地,比照此慣例進轉錄器(決定性、有記錄、upstream 換版 rebase)。
