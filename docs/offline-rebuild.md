# 離線重建手冊

## 前提:離線機需要什麼

| 類別 | 需求 | 說明 |
|---|---|---|
| 編譯器 | `cc` / `c++`(clang 或 gcc) | 唯一假設的外部工具鏈 |
| 建置 | GNU make、cmake ≥ 3.16、bash、tar、xz | — |
| 腳本 | python3(`python3-dev` 標頭套件)、perl | **建置期**使用(chipdb.py、autoconf、OpenROAD 的 Python3 Development 偵測);不進套件 |
| 系統庫標頭 | `libbz2-dev`(Debian/Ubuntu 命名) | or-tools 以 stock FindBZip2 找系統 bzip2(macOS 自帶,離線 Linux 需補裝) |
| 磁碟 | ~10 GB(repo + 中間產物) | OpenROAD/or-tools/abseil/protobuf 編譯體量大;`_builds` 可隨時刪 |

其餘一切 — m4、autoconf、automake、libtool、bison、flex、gperf、pkg-config、zlib、
readline、boost、eigen、libusb、libftdi、tcl、pcre2、swig、spdlog、lemon、cudd、
abseil、protobuf、re2、or-tools、yosys(+ABC)、nextpnr、icestorm、iverilog、
verilator、openFPGALoader、OpenSTA、OpenROAD — 的原始碼都在 `vendor/`,
由 `tools/build.sh` 從零建出。

macOS 額外:`brew install libomp`(OpenROAD 的 OpenMP 模組需要;Linux 的
gcc 自帶 OpenMP,離線 Linux 不需任何 brew 等價物)。

## 打包與重建

```bash
# 有網路的機器:確認 vendor 完整(可重跑覆蓋)
tools/vendor.sh
git commit -am "vendor refresh"

# 打包整個 repo(排除 build 中間物)
git archive --format=tar.gz -o eda-cad-builder.tar.gz HEAD
# 或直接複製工作樹(注意 .gitignore 過濾 _builds/_libs/output)

# 離線機器:
tar -xf eda-cad-builder.tar.gz && cd eda-cad-builder
tools/build.sh          # 全量建置(零網路)
tools/verify.sh         # 驗證
tools/pack.sh           # 產出 output/oss-eda-suite-<os>-<arch>.tar.xz
```

## 離線保證(稽核方式)

`tools/build.sh` 與 `builder/*.sh` 不含任何網路操作(fetch/curl/wget/git clone)。
來源全部來自 `vendor/src/`(見 `vendor/MANIFEST.txt` 的 pin 清單)。
稽核指令:

```bash
grep -rEn "curl |wget |git clone|git fetch|git pull|https?://" tools/build.sh builder/ \
  | grep -v '^\s*#' | grep -v '\.md:' && echo "發現網路操作!" || echo "OK: 零網路"
```

## 各組件建置法一覽

| 組件 | 建置系統 | 備註 |
|---|---|---|
| m4/autoconf/automake/libtool/bison/flex/gperf/pkg-config | autotools(自帶 configure) | 裝進 `_toolchain/`,僅建置期 |
| zlib/readline/libusb | autotools | release tarball 自帶 configure |
| libftdi | cmake | 需要 `CMAKE_POLICY_VERSION_MINIMUM=3.5`(cmake 4) |
| eigen | cmake(header-only) | 同上 |
| boost | b2 | vendored 已 slim(去 doc/tests);static libs;OpenROAD 需 json/serialization 等 compiled libs |
| tcl 8.6 | autotools | 靜態 libtcl8.6.a;script library 進 stage `share/tcl8.6`(environment 設 `TCL_LIBRARY`) |
| pcre2 | autotools | swig 的正則依賴 |
| swig 4.3 | autotools(repo 快照) | `autogen.sh` 生成 configure;OpenROAD 要 SWIG ≥ 4.3 |
| spdlog | cmake | header-only |
| lemon | cmake | gpl/dpl/stt/cts 的圖演算法 |
| cudd 3.0.0 | autotools | fork 樹無 configure → `autoreconf -fi`(toolchain 的 automake/libtool);標頭攤平進 include |
| abseil 20250512.0 | cmake | 全靜態;OpenROAD 直接鏈 `absl::synchronization` |
| protobuf v31.1 | cmake | `protobuf_ABSL_PROVIDER=package`;protoc 一併建 |
| re2 | cmake | 依賴 abseil |
| or-tools v9.14 | cmake | `BUILD_DEPS=OFF`;COIN-OR/HiGHS/SCIP/GLPK 關閉,內建 GLOP/BOP/CP-SAT 保留 |
| icestorm | make | 只裝 icepack/iceunpack + chipdb txt |
| nextpnr-ice40 | cmake | 兩段式:`icestorm-bba`(chipdb.py 產 .bba)→ import(bbasm embed) |
| yosys(0.44) | Makefile | `config-clang`/`config-gcc`;樹內 ABC 一併建 |
| iverilog | autoconf | git tree 需要 `autoconf.sh`(gperf + autoconf) |
| verilator | autoconf | git tree 需要 `autoconf` |
| openFPGALoader | cmake | 經 pkg-config 找 vendored libusb/libftdi/zlib |
| OpenSTA | cmake | **單一建置雙消費**:stage `bin/sta` + `_libs/opensta/libOpenSTA.a`(OpenROAD 以 `USE_SYSTEM_OPENSTA=ON` 連結);CUDD_DIR 指向 vendored cudd |
| OpenROAD 26Q4 | cmake | pin 26Q4 tag(CMake 建置,上游已標 deprecated);`USE_SYSTEM_OPENSTA=ON`;syn 模組/slang 前端經 patch 移除(綜合=yosys);vendored 樹已 slim 回歸測試資料 |

## 已知平台備註

- **macOS**:內建 bison 2.3 / m4 1.4.6 太舊 → `_toolchain` 覆蓋;clang 21 需
  `-Wno-implicit-function-declaration`(iverilog);strip 保留(符號影響小)。
- **Linux**:libusb configure 加 `--disable-udev`(離線機通常無 libudev dev)。
- **cmake 4**:拒絕舊 `cmake_minimum_required` → `cmake_old_ok()` 帶
  `-DCMAKE_POLICY_VERSION_MINIMUM=3.5`。
