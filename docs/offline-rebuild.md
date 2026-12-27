# 離線重建手冊

> 症狀索引式的踩坑清單另見 [docs/pitfalls.md](pitfalls.md)(新增/升級組件前先掃)。

## 前提:離線機需要什麼

| 類別 | 需求 | 說明 |
|---|---|---|
| 編譯器 | `cc` / `c++`(clang 或 gcc) | 唯一假設的外部工具鏈 |
| 建置 | GNU make、bash、tar、xz | **cmake 不需要**:第二組件即 vendored cmake(host 編譯器 bootstrap 自舉進 `_toolchain/`,所有組件自動使用;openroad 上游 CMP0144 需 cmake ≥ 3.27,host 版本不可控) |
| 腳本 | perl | autoconf 生成與建置期雜項;不進套件 |
| 磁碟 | ~20 GB(repo 2.6G + `_builds` 14G + `output` 1.4G + `_libs`/`_toolchain` ~0.9G) | OpenROAD/or-tools/abseil/protobuf/z3/ECP5 chipdb 編譯體量大;`_builds` 可隨時刪 |

**不需要任何系統庫標頭**:zlib/bzip2 等全部 vendored 靜態建置。or-tools 的
`find_package(BZip2 REQUIRED)`(system_deps.cmake)與安裝版 `ortoolsConfig.cmake`
的 `find_dependency(BZip2)` 由 `builder/ortools.sh`、`builder/openroad.sh` 顯式指向
`_libs/bzip2` — 裸離線 Linux 無 libbz2-dev 也照樣建。

**python3 不是前置需求(Phase 2 起)**:套件的第一個組件就是從原始碼自建的 CPython
(`bin/python3` 進套件)。建置期所有 python 用途(meson、pytrellis/ECP5 chipdb bba、
icebox chipdb 生成)與執行期所有 python 工具(sby/eqy/mcy/yosys-smtbmc/icebox 群/
amaranth/migen)都使用套件內 python3,離線機完全不需要預裝。

其餘一切 — m4、autoconf、automake、libtool、bison、flex、gperf、pkg-config、zlib、
bzip2、expat、readline、libffi、CPython、GMP、MPFR、boost、eigen、libusb、libftdi、tcl、pcre2、
swig、spdlog、lemon、cudd、abseil、protobuf、re2、or-tools、yosys(+ABC)、nextpnr、
icestorm、iverilog、verilator、openFPGALoader、OpenSTA、OpenROAD、CaDiCaL、
btor2tools、z3、yices、boolector、bitwuzla(+symfpu)、sby、eqy、mcy、prjtrellis、
amaranth(+依賴)、migen — 的原始碼都在 `vendor/`,由 `tools/build.sh` 從零建出。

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
| cmake 4.5.1 | bootstrap | 裝進 `_toolchain/`(run_component PATH 前置,不進套件),自此一切 cmake 組件用 vendored — host 版本無關(openroad 上游 CMP0144 需 ≥ 3.27;Ubuntu 22.04 內建 3.22 直接 fatal);`--no-system-libs` 全 bundled、離線機只要 make+cc/c++;`cmake_old_ok`(`CMAKE_POLICY_VERSION_MINIMUM=3.5`)赦免舊 min-version 專案 |
| zlib/readline/libusb | autotools | release tarball 自帶 configure |
| bzip2 | Makefile | 上游 1.0.8 無 CMake;`make libbz2.a` 靜態庫 → `_libs/bzip2`;or-tools/openroad 的 stock FindBZip2 顯式指入(裸離線 Linux 免 libbz2-dev) |
| expat 2.11.0 | autotools | static → `_libs/expat`(B5 klayout CLI 從源建置用);**Linux** 另佈 shared `libexpat.so.1` → `stage/lib`(klayout manylinux wheel 的核心 .so 全部 DT_NEEDED 它,manylinux 不捆、裸映像也沒有;darwin wheel 吃系統 `/usr/lib/libexpat.1.dylib`,刻意不佈以免 DYLD_LIBRARY_PATH 反蓋)— 見 builder/expat.sh |
| libffi | autotools | `autogen.sh`(toolchain autoreconf);`MAKEINFO=true` + 預先 touch doc/libffi.info 免 texinfo;給 yosys plugins + CPython ctypes |
| CPython 3.12 | configure/make | `--prefix=/ --without-ensurepip --disable-test-modules --enable-shared`;shared libpython(cocotb VPI/pytrellis 必需);macOS:configure 會把 install_name 算成 `/lib/...`(絕對)→ make 後(安裝前)`install_name_tool` 改 `@rpath` + ad-hoc 重簽,binary rpath `@loader_path/../lib`;Linux:不做 rpath(`$ORIGIN` 過不了 CPython 遞迴展開的 LDFLAGS),建置期由 run_component、搬遷後由 environment 的 `LD_LIBRARY_PATH` 收斂(vvp 同契約);**之後一切 python 都用 `$STAGE_ROOT/bin/python3`** |
| gmp/mpfr | autotools | 靜態;gmp 自寫 .pc(meson 找得到);mpfr 給 bitwuzla |
| libftdi | cmake | 需要 `CMAKE_POLICY_VERSION_MINIMUM=3.5`(cmake 4) |
| eigen | cmake(header-only) | 同上 |
| boost | b2 | vendored 已 slim(去 doc/tests);static libs;OpenROAD 需 json/serialization 等 compiled libs |
| tcl 8.6 | autotools | 靜態 libtcl8.6.a;script library 進 stage `share/tcl8.6`(environment 設 `TCL_LIBRARY`);yosys ENABLE_TCL 也連它 |
| meson/ninja | python/bootstrap | 建置期工具(bitwuzla);meson 由套件 python 執行,ninja 以 `configure.py --bootstrap` 自舉 |
| pcre2 | autotools | swig 的正則依賴 |
| swig 4.3 | autotools(repo 快照) | `autogen.sh` 生成 configure;OpenROAD 要 SWIG ≥ 4.3 |
| spdlog | cmake | header-only |
| lemon | cmake | gpl/dpl/stt/cts 的圖演算法;bitwuzla 亦用(header-only 部分) |
| cudd 3.0.0 | autotools | fork 樹無 configure → `autoreconf -fi`(toolchain 的 automake/libtool);標頭攤平進 include |
| abseil 20250512.0 | cmake | 全靜態;OpenROAD 直接鏈 `absl::synchronization` |
| protobuf v31.1 | cmake | `protobuf_ABSL_PROVIDER=package`;protoc 一併建 |
| re2 | cmake | 依賴 abseil |
| or-tools v9.14 | cmake | `BUILD_DEPS=OFF`;COIN-OR/HiGHS/SCIP/GLPK 關閉,內建 GLOP/BOP/CP-SAT 保留 |
| CaDiCaL | configure/make | 套用 bitwuzla wrap 的 2 個修正 patch;無 make install → 手動佈 lib+標頭(頂層給 boolector、include/cadical 給 bitwuzla) |
| btor2tools | cmake | 靜態 libbtor2parser.a(boolector 的 FindBtor2Tools) |
| z3 | cmake | `Z3_ENABLE_EXAMPLE_TARGETS=OFF`(examples 已 slim);git hash 關閉(vendored 無 .git) |
| yices | autoconf(autothing) | git tree 無 configure → `autoconf`;`--with-static-gmp=<libgmp.a>` + CPPFLAGS 帶 gmp.h(usability 檢測需要) |
| boolector | configure.sh/cmake | `--only-cadical --no-testing --prefix / --path <cadical> --path <btor2tools>`(prefix 用空白分隔參數,不收 `=`);btormc 一併建 |
| bitwuzla | meson | symfpu 以本地 subproject 置入(overlay packagefiles);`-Dmimalloc=false`(0.9.1 是 boolean)、testing/unit_testing=disabled;gmp/mpfr 走 .pc、cadical 走 extra_libdirs |
| sby/eqy/mcy | make/手動 | 純 python 進 bin;eqy 的 C++ plugins 以 yosys-config shim(stage include 路徑)直編;mcy 跳過 gui |
| pypkgs | 複製 + setup.py | 純 python 套件(amaranth/migen、fusesoc/edalize/simplesat/okonomiyaki/attrs/six/pyparsing/pyyaml)複製 → `lib/python3.12/site-packages` + 最小 .dist-info(免 pip);setuptools pin 79.x(80+ 移除 setup.py install);cocotb 1.9.2 以 sdist `setup.py install --prefix=$OUTPUT_DIR`(上游無 manylinux aarch64 wheel;VPI 模組連 shared libpython;setuptools 79 的 install 會忽略 --root,--prefix=/ 會直接寫 /lib);entry script shebang 正規化為 `env python3` |
| icestorm | make | icepack/iceunpack + **icebox.py 工具群(bin)+ chipdb txt(share/icebox)**;icebox_vlog 路徑改相對解析 |
| nextpnr-ice40 | cmake | 兩段式:`icestorm-bba`(chipdb.py 產 .bba)→ import(bbasm embed) |
| prjtrellis | cmake | 套件 python 編 pytrellis(建置期);ecppack/ecpunpack/ecppll 進套件 bin;share/trellis(database/misc/util/timing)進套件 — ecppack 以「相對執行檔」解析 database,天然可搬遷 |
| nextpnr-ecp5 | cmake | `-DTRELLIS_INSTALL_PREFIX`;chipdb 由 trellis_import.py(pytrellis)產 .bba → bbasm embed;裝置 25k/45k/85k |
| yosys(v0.71) | CMake(v0.71 捨 GNUmakefile)| 內建 sv-elab(`read_slang`;slang 核心 v12.1);`-DCMAKE_INSTALL_PREFIX=/usr`(GNUInstallDirs 對 prefix=/ 會加 usr/ 前綴)→ install 期 `--prefix /`;`YOSYS_WITHOUT_READLINE=ON` 兩平台、`YOSYS_ENABLE_UNIT_TESTS=OFF`、slang 開;vendored zlib/libffi/tcl 走 PKG_CONFIG_PATH(`.pc`);darwin frameworks 走 LDFLAGS;樹內 ABC(`abc/.gitcommit` 須寫 hex gitlink);bison ≥3.6 來 _toolchain — 旗標對照表見 [sv-frontend.md](sv-frontend.md) |
| iverilog | autoconf | git tree 需要 `autoconf.sh`(gperf + autoconf) |
| verilator | autoconf | git tree 需要 `autoconf` |
| fftw | autotools | 靜態 → `_libs/fftw`(ngspice `fft` 後端;`--disable-shared --disable-fortran`;release tarball 的 AC_CONFIG_FILES 列了 tests/ doc/ mpi/ → 不可 slim;GPL-2.0-or-later,ngspice 為 BSD/GPL 雙授權 → 連結後的 binary 以 GPL 面發佈)|
| ngspice | autotools | `--with-readline=no`(內建 tecla,免 curses 依賴鏈)`--enable-xspice`(47 的 cktsopt.c 無條件引用 XSPICE-only enum,disable 必炸)`--enable-relpath` 可搬遷;`--with-fftw3`(預設 yes)靠 CPPFLAGS/LDFLAGS 指 `_libs/fftw`、`LIBS=-lm`(AC_CHECK_LIB 測試程式在 Linux 要 -lm)— configure 找不到 fftw 會**靜默退回內建 FFT**,所以 builder 兩道檢查:config.h 的 `HAVE_LIBFFTW3` + binary 的 `fftw_execute` 符號;verify gate「ngspice fft 走 FFTW」對拍 |
| openFPGALoader | cmake | 經 pkg-config 找 vendored libusb/libftdi/zlib |
| OpenSTA | cmake | **單一建置雙消費**:stage `bin/sta` + `_libs/opensta/libOpenSTA.a`(OpenROAD 以 `USE_SYSTEM_OPENSTA=ON` 連結);CUDD_DIR 指向 vendored cudd |
| OpenROAD 26Q4 | cmake | pin 26Q4 tag(CMake 建置,上游已標 deprecated);`USE_SYSTEM_OPENSTA=ON`;syn 模組/slang 前端經 patch 移除(綜合=yosys);vendored 樹已 slim 回歸測試資料 |
| cython 0.29.37 / numpy 1.26.4 / absl-py / protobuf(py) | setup.py install(複製式安裝) | XLS 建置期產生器依賴;numpy 建置要 `distutils-precedence.pth`(手補)+ 先 import setuptools + `msvccompiler` stub(setuptools 74+ 移除;見 builder/pypkgs.sh);numpy install 段繞過新 setuptools 的 scripts copy bug,手動複製 build 產物 |
| boringssl 0.20251002.0 | cmake | 只為 XLS big_int 的 BN_*;`gen/sources.cmake` 與 pki/tool 目錄不可 slim(generate/install 需要);BUILD_TESTING=OFF 免 Go |
| XLS v0.0.0-10303-gf677ff3a8 | 自產 CMake(`tools/gen_xls_cmake.py` 產 `builder/xls-cmake/`,commit 產物) | 上游 Bazel-only;詳見 docs/pitfalls.md「Phase 5」。建置動線:prepare(複製 vendor)→ patches(grpc-cut/statusor-ref/strong-ordering/subprocess)→ mutexlock 取址正規化 → python 產生器(estimator lookup/pipeline binpb;numpy+nnls shim)→ cmake → 三 binary(ir_converter_main/opt_main/codegen_main)+ DSLX stdlib 進 `share/xls/dslx/stdlib` |
| Magic 8.3.715 | autotools | headless(無 GUI 依賴);`PYTHON3=$STAGE_ROOT/bin/python3` 覆寫 configure(`@PYTHON3@` 缺 python 會變字面 "no" → makedbh shebang 死;MCPP 退化成 cpp 對 tech 檔 `#` 註解炸);**Linux** make CLI 覆寫 `LDFLAGS=-L$LIBS_ROOT/zlib/lib LIBS="-lm -lz"` 一次帶齊(configure 的 `*-linux*` 分支清空 LDFLAGS、tclmagic.so 規則尾只吃 LIBS)— 四連雷全錄 docs/pitfalls.md「magic 連環雷」;darwin 加 CoreFoundation/CoreServices frameworks;安裝後 wrapper 改以自身位置算 `CAD_ROOT=<prefix>/lib` |
| netgen(6135d49)| autotools | 同 magic 的框架;zlib 走 LDFLAGS;darwin frameworks;binary 名 `netgen-lvs`(避開與系統衝突)|
| slang v11.0(+ fmt 12.1.0、pybind11 v3.0.4)| cmake | 獨立 SV driver + pyslang(benchmark 評分前端;非綜合前端)。FetchContent 以 `FETCHCONTENT_SOURCE_DIR_*` 指向 vendor;mimalloc/cpptrace/Catch2/tests 關閉;只裝 `slang_Runtime`(prefix `/usr` configure、`--prefix /` 安裝);pyslang 模組由 builder 排進 site-packages(不安裝會觸網 pip 的 `pylib` 組件)。詳見 docs/sv-frontend.md 補記 |
| orfs(ORFS 26Q4)| 純複製(零編譯)| `vendor/src/orfs` = whitelist 子集(tools/vendor.sh Phase 7 段);整樹 → `share/orfs/flow`;smoke = 樹完整性;platforms 由 pdk-sky130 佈入(ORFS 以 `$(FLOW_HOME)/platforms/<name>` 尋址);執行期 env(YOSYS_EXE/OPENROAD_EXE/KLAYOUT_CMD/…)由 environment 提供。**ibex 設計(A6)建置期 materialize**:`designs/src/ibex/` = `tests/ibex/ibex_core.f` 清單的 vendored RTL(前綴剝除 + include 目錄整棵)+ `files.f`,`designs/sky130hd/ibex/` = `tests/orfs/ibex/` 三檔 — 不進 whitelist(vendor refresh 會蓋 authored 檔);跑法 `DESIGN_CONFIG=designs/sky130hd/ibex/config.mk`(slang 前端)|
| pdk-sky130(volare `sky130-c6d73a35`)| 純解壓(external mirror)| mirror = `vendor/external/pdk-sky130`(submodule)(fetch-external.sh 於網路機取得);volare 9 個 library 分片 → `share/pdk/sky130/{sky130A,sky130B}`;ORFS sky130hd platform tarball → `share/orfs/flow/platforms/`;smoke = make -n 乾跑(`do-1_synth do-gds`,⚠️ 全圖 -n 會炸在 byproduct SDC,見 pitfalls);mirror 缺失 = die 帶補救指引 |
| klayout 0.30.14(wheel)| 純解壓(external mirror)| external repo 的 `install.sh <prefix>` 解 wheel → `lib/python3.12/site-packages`(平台自動選;manifest 先驗);另寫 `bin/klayout` shim(`-b -v -r <py> -rd k=v`;`-zz/-nc` 吞掉)— ORFS 的 KLAYOUT_CMD 進入點;`-v` 支援必備(scripts/klayout.sh 探測先行)|

## 已知平台備註

- **macOS**:內建 bison 2.3 / m4 1.4.6 太舊 → `_toolchain` 覆蓋;clang 21 需
  `-Wno-implicit-function-declaration`(iverilog);strip 保留(符號影響小)。
- **Linux**:libusb configure 加 `--disable-udev`(離線機通常無 libudev dev)。
- **cmake 4**:拒絕舊 `cmake_minimum_required` → `cmake_old_ok()` 帶
  `-DCMAKE_POLICY_VERSION_MINIMUM=3.5`。
