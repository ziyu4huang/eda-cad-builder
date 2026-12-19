# 已踩過的坑與修法(pitfalls)

> 目的:新增/升級組件時先掃這份清單,避免重蹈。每條 = 症狀 → 根因 → 修法(修法都已寫進對應 builder/*.sh)。
> 跨 session 的建置筆記主體在 [docs/offline-rebuild.md](offline-rebuild.md);這裡是「症狀索引」。

## 建置期 python(self-contained 政策)

| 症狀 | 根因 | 修法 |
|---|---|---|
| 建置腳本 `python: not found` / `python3: not found`(Error 127) | 裸機沒有 python,或 configure 探測 `python3` 失敗退回 `python`(yosys Makefile) | 一律 `export PATH="$STAGE_ROOT/bin:$PATH"` 前置套件 python(yosys/verilator/openroad/z3 …皆中過) |
| builder smoke 誤用 host python,import 不到套件內容 | run_component 的 PATH 沒有 stage bin;`#!/usr/bin/env python3` 解析到 host | smoke 明確用 `"$STAGE_ROOT/bin/python3"` 呼叫,不依賴 `env` |
| CPython sysconfig `purelib` 回傳絕對路徑且含 stage 前綴 | DESTDIR 安裝的 python 由 argv0 推導 prefix | site-packages 路徑運算先判斷是否已含 stage 前綴(見 builder/pypkgs.sh) |
| sby 需要 sqlite3 / mcy、sby 需要 click | CPython 純編譯沒有 `_sqlite3`(需 sqlite dev);前端有 PyPI 依賴 | vendor sqlite amalgamation(builder/sqlite.sh)+ click 進 pypkgs;**順序**:pypkgs 必須排在 sby 之前 |
| `libcocotbvpi_icarus.vpi` 找不到(cocotb e2e + SERV e2e 兩 verify 閘紅;**2026-12-14 darwin 全量冷建首測抓到**) | setuptools 79 的 legacy `setup.py install` 預設走 **egg** 模式 → site-packages 只落 `cocotb-1.9.2-py3.12-macosx-….egg/cocotb/libs/`,無平鋪 `cocotb/`;verify.sh 的 `vvp -M "$SITE/cocotb/libs"` 找不到 VPI 模組。暖樹時代靠 12-10 打包期的**舊平鋪殘留**蒙混(`import cocotb` smoke 也照過 — egg 的 easy-install.pth 兜住 import 面),冷建清掉殘留才現形 | `install --prefix=… --single-version-externally-managed --record=/dev/null` 強制平鋪直裝(pypkgs.sh cocotb 段);通則:**smoke 只驗 import 面 — VPI/dylib 等實體檔要對路徑驗存在**;與 magic bash 3.2 坑同構:新組件/新安裝法上車當輪跑一次冷路徑驗證 |

## 靜態庫連結(兩平台行為不一致的高危區)

| 症狀 | 根因 | 修法 |
|---|---|---|
| macOS 過、Linux `fatal error: xxx.h: No such file or directory` | 上游 CMake 只 link 不加 include(macOS 靠 SDK 內建標頭蒙混:zlib.h、tcl.h 等) | `opensta.sh`/`openroad.sh` 補 `-DCMAKE_CXX_FLAGS="-I$LIBS_ROOT/zlib/include"`;eqy shim 補 `-I$LIBS_ROOT/tcl/include` |
| or-tools/openroad configure 報 `Could NOT find BZip2`(裸離線 Linux;macOS 無感) | ortools **兩處**硬性 BZip2:`cmake/system_deps.cmake` 的 `find_package(BZip2 REQUIRED)` + 安裝版 `ortoolsConfig.cmake` 的 `find_dependency(BZip2)`;stock FindBZip2 要 bzlib.h + libbz2 — macOS SDK 自帶,裸 Linux 無 libbz2-dev 直接爆;且 `libortools` 對 `BZip2::BZip2` 是 PUBLIC link,系統 shared lib 會變 openroad 的 runtime DT_NEEDED | vendored bzip2 1.0.8 靜態庫(`builder/bzip2.sh` → `_libs/bzip2`,`make libbz2.a` + `-fPIC`);`ortools.sh`/`openroad.sh` 顯式 `-DBZip2_ROOT:-DBZIP2_INCLUDE_DIR:-DBZIP2_LIBRARY_RELEASE:` 三 cache var 指入(消費端 configure 期的 find_dependency 吃同一組 cache var)→ 兩平台統一靜態連結,免 runtime 依賴 |
| ortools 指向 vendored 後 openroad **仍**動態連系統 libbz2(Linux 裸機連結期 `cannot find -lbz2`) | b2 自動偵測系統 libbz2 後,boost-install 生成的 `libboost_iostreams-variant-static.cmake` 帶**裸名** `bz2`、`z`(`INTERFACE_LINK_LIBRARIES` → `-lbz2`);OpenROAD 實際零 BZ2 引用(`nm -u` 無 BZ2_*) | `boost.sh` 加 `-sNO_BZIP2=1` 關閉 iostreams bz 支援;建置後 sed config 把裸名 `z`(`;z>`/`:z>`/` z)` 形態)釘成 vendored `libz.a` 絕對路徑,grep 斷言無殘餘裸名 bz2。診斷法:openroad build 的 `link.txt` grep bz2 定位誰塞的 |
| openroad 編譯期 `include/sta/Format.hh` 找不到 `fmt/core.h`(GCC 11;macOS 有 std::format 無感) | OpenSTA 上游偵測無 std::format 時走 spdlog bundled fmt,但 headers 只放在 **build-tree symlink**(`_spdlog_fmt/fmt`),`target_include_directories(OpenSTA PUBLIC)` 綁絕對 build 路徑 — install 從不帶走 → 消費端 `-I _libs/opensta/include` 缺 fmt | `opensta.sh` install 後把 `$LIBS_ROOT/spdlog/include/spdlog/fmt/bundled` 實佈進 `$OUTPUT_DIR/include/fmt/` + `$LIBS_ROOT/opensta/include/fmt/`(`<fmt/core.h>` 直接可見,免 patch 上游;bundled fmt header-only 免連庫) |
| 裸機 openroad configure `Policy "CMP0144" is not known`(cmake 3.22 fatal) | 上游 CMakeLists 帶 `cmake_policy(SET CMP0144 NEW)`(需 cmake ≥ 3.27);host cmake 版本不可控(Ubuntu 22.04 內建 3.22),且未來其他新政策同風險 | **bundle cmake**:vendor cmake 4.5.1,`builder/cmake.sh` 以 host 編譯器 bootstrap 自舉到 stage(第二組件,zlib 之前),自此 host cmake 完全無關;兩平台版本統一後 `cmake_old_ok`(cmake 4 赦免旗標)也跨平台一致 |
| 裸機 cmake bootstrap `Could not find OpenSSL`(cmcurl fatal;macOS 無感) | bootstrap 的 bundled curl 預設要 TLS;macOS 被 brew openssl 蒙混,裸機無 libssl-dev 直接炸(教訓 2 標準案例) | bootstrap `-- -DCMAKE_USE_OPENSSL=OFF`(離線零網路,無 TLS 需求;兩平台一致走 no-openssl) |
| Linux undefined reference(`boost::iostreams::zlib::*`)但連結行明明有 lib | EXE_LINKER_FLAGS 排在物件檔「前面」,static archive 提早被丟棄 | 放 `CMAKE_CXX_STANDARD_LIBRARIES`(每條 link line 最尾端);且 `-D` 要帶型別(`:STRING`),否則快取變數 UNINITIALIZED 判 false |
| `relocation R_AARCH64_...: recompile with -fPIC`(static .a 進 .so) | 靜態庫沒編 PIC;libtrellis 強制 SHARED、CPython `_sqlite3` 連 static libsqlite3.a | boost:b2 的 `pic` feature 在 1.92 已移除 → `cxxflags=-fPIC`;sqlite:CFLAGS 加 `-fPIC` |
| `-lxxx` 在 configure 檢測判 no | static archive 的依賴(pthread/dl)順序在它前面 | 依賴寫進 .pc 的 `Libs:`(sqlite3.pc:-lsqlite3 -lpthread -ldl -lm) |
| yices 判 static gmp「not usable」 | configure 的 AC_RUN_IFELSE 檢測沒帶 `-I` 找不到 gmp.h | `CPPFLAGS="-I$LIBS_ROOT/gmp/include"` + `--with-static-gmp=<libgmp.a>` |

## magic 在 Linux 裸機的連環雷(2026-12-13,runs #5–#10 實證;darwin 全被系統庫蒙混)

| 症狀 | 根因 | 修法 |
|---|---|---|
| `./scripts/makedbh: cannot execute: required file not found`(make 第一步) | configure 的 `AC_PATH_PROG(PYTHON3)` 找不到 python3 → `@PYTHON3@` 被換成字面 `no` → 生成檔 shebang `#!no`;darwin 因系統有 python 蒙混 | `export PYTHON3="$STAGE_ROOT/bin/python3"` 再 configure(configure 有使用者覆寫路徑);builder 另有 shebang sed 雙保險 |
| `minimum.tech.in:36: invalid preprocessing directive #mzrouter` | 找不到 python 時 MCPP 退化成 `$CPP -x c`,而 cpp 吃不了 magic tech 檔的 `#` 註解(scmos tech 由 preproc.py 生成) | 同上:PYTHON3 覆寫後 `MCPP = python3 preproc.py`,cpp 路徑不再被踩 |
| `cannot find -lz`(tclmagic.so / magicexec 連結) | configure 的 `*-linux*` SHLIB 分支**無條件 `LDFLAGS=""`**,env 的 `-L zlib` 被丟掉;darwin 分支保留 env、且 macOS SDK 自帶 libz 蒙混 | make CLI 變數覆寫 `LDFLAGS=-L$LIBS_ROOT/zlib/lib`(defs.mak 的 LDFLAGS 在 linux 為空,CLI 覆寫自動傳子 make,不碰 tcl 連結規格) |
| `tclmagic.so: undefined symbol: gzopen`(runtime;verify 第一步 magic -dnull 即死) | tclmagic.so 的規則尾只有 `-lc ${LIBS} ${LIB_SPECS}`(ZLIB_FLAG 不在該規則上);`${LIBS}` 在 linux 為空 → `-lz` 沒進連結 → gzopen/gzdopen 留 UND。縮小實驗:ld 對 `-shared` + 靜態 libz.a **會**拉成員(即使 `--version-script local: *;` 把它藏成 local,內部引用照樣解析),前提是 `-lz` 有上台面 | make CLI 覆寫 `LIBS="-lm -lz"`(兩個都要:`-lm` 給 static libtcl8.6.a 的 exp/log…、`-lz` 給 .so 的 calma/cif/ext2spice)。⚠️ 只補 `-lm` 會蓋掉同名變數原有的 `-lz`(run #10 的二過) |
| `LDFLAGS_MAKE_ARGS[@]: unbound variable`(**darwin 冷建** magic 8s 即死;2026-12-14 首次全量冷建實測抓到) | bash 3.2(macOS 系統 bash)+ `set -u` 下,空陣列 `"${arr[@]}"` 展開 = unbound variable(4.4 前的既有行為);`LDFLAGS_MAKE_ARGS` 只在 linux 分支賦非空值 → darwin 恆空恆炸;此前 darwin 端從未走過全量冷路徑(暖樹時代 magic 未入 components.tsv / 走的是已建樹),冷建基線量測第一次把它帶上場 | `${arr[@]+"${arr[@]}"}` 展開前先測綁定:空陣列 → 零參數、非空 → 逐元素,bash 3.2/5.x 皆安全(magic.sh 兩處 make 已改)。通則:**組件進 components.tsv 當輪就跑一次 `ONLY=<comp>` 從零冷路徑驗證**,別等下一次全量冷建才現形 |

**通則重申**:magic 這類 autotools 老專案的「darwin 綠」不代表 Linux 綠 — 系統 SDK
(libz.dylib、libSystem 的 libm、dyld 的 bundle 符號解析)各矇掉一層,四顆雷要靠
Linux fresh-tree 全量驗證才會現形。verify.sh 的裸工具子 shell 也藉此補了 `|| true`
(工具崩潰必須判 `bad`,不是殺死整個 verify)。

## 上游怪癖(版本綁定)

| 症狀 | 根因 | 修法 |
|---|---|---|
| bitwuzla configure 試圖上網抓 cadical | meson wrap 的 subproject 目錄名由 wrap 的 `directory = <name>` 決定(非 subproject 名);有 wrap-file 時還要 `.meson-subproject-wrap-hash.txt` | 置放來源到 wrap 指定的目錄名 + 寫入 wrap 檔 sha256;bitwuzla 0.9.1 pin cadical **rel-2.1.2**(master 已是 3.0.1,勿混用 packagefiles) |
| yosys v0.71 `write_smt2` 報 `Unsupported cell type $check`(0.44 時代 `prep` 完直接寫即可)| v0.71 拒收 assert/assume(`$check` cell)— 要求先過 `async2sync`(或 `clk2fflogic`)把 formal 性質落地;sby 前端不受影響(它自己按 mode 插前置)| 直接驅動 yosys-smtbmc 的流程在 `prep` 之後補 `async2sync`(verify.sh smtbmc gate 已改)|
| sby 呼叫 bitwuzla 報 `invalid option '--smt2'` | **已隨 yosys v0.71 消解**:新版 smtio(backends/smt2/smtio.py)原生探測 `--lang`、無旗標驅動 bitwuzla;0.44 時代的「安裝後 patch smtio.py」已自 builder/yosys.sh 拿掉 | (歷史修法:0.44 的 smtio 用舊旗標,安裝後 patch bitwuzla 專屬無旗標 branch) |
| `./iverilog-產物` 無法直接執行(空 `#! ` shebang) | vvp.conf 的 `flag:VVP_EXECUTABLE` 被刪(prefix=/ 的絕對路徑不可用) | 改寫成 `flag:VVP_EXECUTABLE=/usr/bin/env vvp`(PATH 式可搬遷);yosys 測試 bram/fmt/sim/various 依賴此行為 |
| iverilog `FST support disabled since zlib not available` | configure 偵測不到 zlib(裸 Linux);且命令列 `LDFLAGS=` 會**覆蓋 env LDFLAGS** | 餵 vendored zlib;Linux 的 `--allow-multiple-definition` 要把 `-L` 併進同一個命令列 LDFLAGS |
| libffi make 在 doc/ 掛 makeinfo | git tree 無預生成 info;`MAKEINFO=true` 擋不住子目錄規則 | build 前 `touch doc/libffi.info` |
| cmake `-DVAR=...` 設了卻沒效 | 無型別 → UNINITIALIZED cache var,`if(VAR)` 判 false | `-DVAR:STRING=...` |
| boolector configure.sh 拒收 `--prefix=/` | 它只收空白分隔參數 | `--prefix / --path <dir>`;cmake 舊版相容走 `CMAKE_OPTS` env |
| z3 configure 找不到 examples / 要 git describe | vendored 樹 slim 掉 examples、無 .git | `-DZ3_ENABLE_EXAMPLE_TARGETS=OFF -DZ3_INCLUDE_GIT_HASH=OFF -DZ3_INCLUDE_GIT_DESCRIBE=OFF`;z3 會把東西裝到 `usr/` → GNUInstallDirs 覆寫 + 防禦性併回 |
| z3 5.5.0 建置炸 `#include <format>` not found / `std::format` 未宣告(gcc11 裸機 — RH8 devtoolset、Ubuntu 22.04 預設;macOS/gcc13 無感)| z3 5.5.0 在 6 個 `src/ast/*.cpp` 直接用 C++23 `<format>`;libstdc++ **13** 起才有(gcc11 沒有)→ 裸機手工建置必炸 fatal error| `builder/z3.sh` 建置期把 spdlog bundled fmt(11.0.2,repo 內既有,與 opensta.sh 的 `<fmt/core.h>` 同源)以 `FMT_HEADER_ONLY` 佈進 `src/util/fmt/`、生成 `src/util/std_format_compat.h`(有真 `<format>` 原封轉入;沒有 → `using fmt::format` 提供真實語意,29 個呼叫端參數全為 unsigned/int/std::string/const char*,fmt 原生支援)+ sed 改寫 include,並 grep 斷言無殘留裸 include(上游升級新增檔案 → 加進 sed 清單)。`-DZ3_FORMAT_SHIM_FORCE` 測試開關限「無 `<format>` 宣告」的編譯器用(gcc13+/libc++ 全樹建置時標準庫標頭會宣告真 `std::format`,與 shim 並存必 ambiguous)|
| icestorm 的 install sed 產生 `//share/icebox`(雙斜線) | PREFIX=/ + 模板拼出雙斜線 | 修復 pattern 用 `"[/*]*share/icebox"` |

## Phase 3:ngspice / cocotb / OpenROAD P&R e2e

| 症狀 | 根因 | 修法 |
|---|---|---|
| yosys `dfflibmap`/`abc` 讀 liberty 報 `Syntax error in liberty file on line 1` | yosys/abc 的 liberty reader **不吃 gzip**(僅 OpenSTA 有 zlib 支援);.gz 內容當 binary 解析 | fixture 一律放未壓縮 `.lib`(trim 後單檔僅數十 KB,直接進 repo) |
| dfflibmap 對原始 asap7 lib 報同上 line 1 | yosys liberty parser 不吃「前導註解」(BSD 授權塊) | trim 輸出從 `library (` 起頭;授權聲明移記 docs/產生器註解 |
| abc pass 報 `Cannot open input file "...lib,...lib"` | yosys 0.44 的 `abc -liberty` **不拆逗號串**(整串當一個檔名;新版才支援多檔) | trimmer 直接產「合併版」combinational lib(ORFS 同款;template 只取一份防重複) |
| yosys 綜合輸出 netlist 缺 library-level 屬性→abc 解析失敗 | trim 時把 `library {` 與首群組之間的屬性(units/nom_*/default_)當 header 丟了 | trimmer 保留 body 前段屬性文字(見 tools/make_asap7_pnr_fixture.sh) |
| ngspice-47 `--disable-xspice` 建置炸 `OPT_ENH_RSHUNT undeclared`(cktsopt.c) | 上游 bug:cktsopt.c 無條件引用 `#ifdef XSPICE` 保護的 enum | `--enable-xspice`(自帶零依賴,繞過) |
| CPython `--enable-shared` 後安裝的 python3 `-V` 直接 Abort trap 6 | configure 以 prefix=/ 把 install_name 算成 `/lib/libpython3.12.dylib`(絕對路徑;make 靠 RUNSHARED=DYLD_LIBRARY_PATH 撐過)→ dyld 照絕對路徑找,rpath 對絕對 dependency 無效 | `make` 後(安裝前)`install_name_tool -id @rpath/...`(dylib)+ `-change`(binary)再 ad-hoc `codesign` — 在安裝前做,之後 consumer(pytrellis/cocotb)的 dependency 才會天生記 `@rpath` |
| OpenROAD `initialize_floorplan` 後 `set_routing_layers` 報 `Missing track structure` | asap7 tech LEF 無 TRACKS 定義 | floorplan 後 `make_tracks`(逐層給 pitch) |
| `make_tracks` 報 `x_offset -0.27 not >= 0`(M2/M4…) | asap7 tech LEF 的 OFFSET 是負值,OpenROAD make_tracks 拒收 | 逐層顯式 `-x_offset 0 -y_offset 0`(兩個 offset 都要給,否則仍吃 LEF 預設) |
| `global_placement` 報 `clk toplevel port is not placed` | GPL 前未放 IO pins | global_placement 前 `place_pins -hor_layers M4 -ver_layers M5`(asap7) |
| `estimate_parasitics -global_route` 報 unknown flag | 26Q4 旗名是 `-global_routing` | `estimate_parasitics -global_routing` |
| OpenROAD report_checks slack 出現 `-525 ns` 這種天文數字 | asap7 liberty `time_unit = 1ps` → OpenSTA user units 跟著是 ps,`create_clock -period 1.0` 其實是 1 皮秒 | SDC 數字換算:`period 1000` = 1ns、`delay 150` = 150ps |
| Linux shared python3 安裝後 `libpython3.12.so.1.0: cannot open shared object` | 想用 `-Wl,-rpath,$ORIGIN/../lib`:CPython 的 LDFLAGS 是「遞迴展開」make 變數,`$ORIGIN` 會被展開多輪(`$ORIGIN`→`RIGIN`、`$$$$ORIGIN`→bash `$$` 展成 PID)→ RUNPATH 全爛 | **放棄 Linux rpath**,與 vvp 同契約:run_component(建置期)與 environment(搬遷後)設 `LD_LIBRARY_PATH=$STAGE_ROOT/lib`;macOS 維持 install_name_tool→`@rpath` 路線 |
| cocotb gpi 報 `Unable to open lib : dlopen(, ...)`(空檔名) | embed.cpp 以 `LIBPYTHON_LOC` env 定位 libpython,build 期未烤出正確值 | runtime 顯式給 `LIBPYTHON_LOC=$STAGE/lib/libpython3.12.dylib`(Linux:`.so.1.0`) |
| ngspice 在 verify.sh 必 FAIL、單跑必過 | common.sh 的 `set -o pipefail`:`cmd | grep -q` 早退 → cmd 吃 SIGPIPE(141)蓋掉 grep 的 0 | 產物寫檔再對檔 grep;或 pipeline 末段不早退(吃完整輸出)|
| nextpnr-ice40 在 Linux `ld: cannot find -lz`(Phase 2 過、後來炸)| boost_iostreams 的 link 介面帶裸 `-lz`;舊 prereq 映像有 zlib1g-dev 蒙混,v2 精簡映像移除後現形(ecp5 腳本早有此修,ice40 漏)| `-DCMAKE_EXE_LINKER_FLAGS="-L$LIBS_ROOT/zlib/lib"`(vendored libz.a 靜態連結,本來就是設計)|
| ngspice 在 fresh clone 的另一台 host 炸 `missing: line 81: aclocal-1.16: command not found`(Error 127);docker(cp -a 保 mtime)與 macOS 都蒙混 | git checkout 把全樹 mtime 重置為 checkout 當下、依 index(字母)序遞增 → `configure.ac` 比 `aclocal.m4`「新」;Linux GNU make ≥ 4.3 以 **ns 精度**比較 → 觸發 maintainer-mode 重生(`aclocal.m4`←`configure.ac`、BUILT_SOURCES←`.y/.l`),裸機沒有 automake 1.16(tarball 生成者的版本號寫死在 missing 呼叫裡)→ 127;macOS 內建 make 3.81 只做**秒級**比較,同秒視相等 → 蒙混。**上游刻意讓它預設炸**:`configure.ac:AM_MAINTAINER_MODE([enable])` → configure 內 `USE_MAINTAINER_MODE=yes` 為預設值、`aclocal-${am__api_version}`(1.16,configure:3337)寫死 | 雙防線:①`builder/ngspice.sh` 於 configure 前依依賴序 touch:來源(`.ac/.am/.m4/.y/.l/.admst`)→ `aclocal.m4` → `configure`/`config.h.in` → `Makefile.in`/`GNUmakefile.in` → yacc/lex 產生物。②configure 加 `--disable-maintainer-mode`:Makefile 內 `$(ACLOCAL_M4)`/`configure`/`Makefile.in`/`.y/.l` 重建規則整批掛 `@MAINTAINER_MODE_TRUE@` 閘,disable 後註解掉 → 即使 mtime 再爛也不評估(已實驗:同 skew 下預設 127、此 flag 不觸發)。「tarball pre-generated autotools + 經 git 傳輸」的組件炸同錯,套同一條鏈。裸機救火(第三方手工建置)可用 host autotools `autoreconf -i -f` 重生整套 — 版本號隨 host 變(1.17 → host 有 `aclocal-1.17`)、mtime 鏈也變正;但產物隨 host autotools 版本漂移,違反離線契約,**不得進 build.sh** |

## 測試/驗證基礎設施

| 症狀 | 根因 | 修法 |
|---|---|---|
| 跨 suite 平行跑 yosys 測試時隨機掛(compiling 同一個 tools/cmp_tbdata 等) | 上游 `make test` 是序列語意,套件間有共享暫存 | regression 的 yosys suites 序列執行 |
| yosys/arch 掛 `declare -A`、yosys/memories 缺 gawk | 測試機工具限制(macOS bash 3.2、無 gawk) | 帶理由 SKIP(`tools/regression.sh`),非建置問題;verific(專有庫)/vloghtb(需網路)設計性排除 |
| regression 全部 0 秒 FAIL | log 檔名含 `/` 無法開檔 | suite 名做 `${name//\//__}` sanitize |
| Linux VM 驗證遇 header EBADF、ELF 二進位消失 | OrbStack 對 macOS /tmp 共享目錄的檔案層損毀 | 工作樹放 **docker volume**(原生 ext4),一次性 `cp -a` 進去;斷網續建模板見 docs/offline-rebuild.md |
| icebox asc↔hlc roundtrip 掛(IO tile ieren None) | icestorm main 上游缺陷(對 PnR 產生的 asc) | 已知限制;smoke 改用 stat/explain/vlog + icepack↔iceunpack |

## 打包/搬遷

| 症狀 | 根因 | 修法 |
|---|---|---|
| 工具執行期找不到 libtrellis | prjtrellis 強制建 SHARED;binary 以 `@loader_path/../lib/trellis` rpath 找 | runtime 庫(dylib/so)佈到套件 `lib/trellis/`;share/trellis 進套件(ecppack 相對執行檔解析 database) |
| icebox_vlog 找不到 chipdb | install sed 出絕對路徑(還含雙斜線) | 裝完 sed 成「相對 `__file__` + ICEBOX env」解析 |
| **任何** `rm -rf "$OUTPUT_DIR"/<共用目錄>` | stage 是所有組件共用的樹(例:yices 清 libyices 時把整個 lib/ 連 python stdlib 一起刪) | 只刪明確的檔案 glob(`libyices*.a`),絕不刪共享目錄 |

## Phase 4(SERV 真設計基線)

| 症狀 | 根因 | 修法 |
|---|---|---|
| iverilog 對 serv_state 報 `Unable to bind wire/reg/memory 'trap_pending'`(declaration after use) | 上游只用 Verilator/RISCOF,從沒踩 iverilog「宣告須在使用前」的前向引用限制 | 快照內前移 `wire trap_pending` 宣告(vendor 快取保持原樣;diff 僅此一處,註記在檔內) |
| cocotb 報 `Unable to accurately represent 1(ns) with the simulator precision of 1e0` | SERV rtl 檔無 `timescale`,iverilog 混編時精度落 1s → cocotb 的 ns Timer 無法表示 | 快照 17 檔統一補 `timescale 1ns/1ps`(同 cocotb_counter.v 前例) |
| cocotb 讀值炸 `Unresolvable bit in binary string: 'x'` | RESET_STRATEGY=MINI 下復位期間部分輸出仍 X;cocotb 1.9 對含 X 讀值直接 raise | `COCOTB_RESOLVE_X=ZEROS` + TB 自帶 `_int()`(binstr 字串層代換 x/z→0) |
| cocotb `_int(dut.sig.value)` 明明有值卻回 0 | 對 BinaryValue 再取一次 `.value`(雙重包裝)在 iverilog VPI 下得 0 | `_int` 只收 `sig.value` 的「結果」一次,以 `.binstr` 做字串層處理;勿雙重 `.value` |
| cocotb TB 偵測不到 dbus 寫入(plain TB 同協議卻過) | negedge 相位讀 `o_dbus_dat` 撞上 bufreg 同 posedge 的移位(讀到移位後值),cyc/we 卻是上一相位快照 → 快照不一致 | 改在 clk 低相位用「同一快照」讀 cyc/we/adr/dat 判寫入(等效 plain TB posedge 取 pre-NBA 值) |
| OpenROAD DRT-0305 `Net zero_ of signal type GROUND is not routable by TritonRoute` | abc 不確定產生常數 concat(dbus 位址 [1:0] 恆 0 等)→ 常數 net 被 verilog reader 標成 GROUND,detailed_route 拒絕;`clean -purge` 清不掉 concat 內的常數位元 | 綜合尾端 `hilomap -singleton -hicell TIEHIx1_ASAP7_75t_R H -locell TIELOx1_ASAP7_75t_R L`(fixture 白名單加 tie cells);wrapper 只曝露 `o_dbus_adr[31:2]` 減少常數面 |
| nextpnr-ecp5 `Unsupported package 'CABGA756' for 'LFE5U-25F/45F'` | nextpnr-ecp5 的 CABGA756 package 只有 85k 有 | SERV(170 port bits)用 `--85k --package CABGA756` |
| SERV P&R slack -5ns(1ns period) | 最小化流程無 repair_timing、abc 只給 2-input 閘 → 深組合鏈 | 預期行為;SERV gate 判準 = 流程通 + DRT 零 violation + 產物,slack 記 QoR |

## Phase 5(XLS HLS 前端)

| 症狀 | 根因 | 修法 |
|---|---|---|
| protoc 拒編 `xls/ir/op.proto`:`edition 2024 is later than maximum supported 2023` | 上游約 2026-10 起把 *.proto 遷到 edition 2024(`import option` 語法也是 2024 專屬);vendored protobuf 31.1 最高支援 edition 2023 | pin 遷移前的 XLS 週發(v0.0.0-10303-gf677ff3a8;10402 之後開始遷移)。升 XLS 到 main 需先把 protobuf 升到 ≥33 並重編 or-tools→openroad 整條鏈 |
| XLS 上游 Bazel-only(MODULE.bazel;grpc/boringssl/riegeli 等重依賴) | 上游無 CMake 建置 | `tools/gen_xls_cmake.py` 解析 BUILD 檔的依賴閉包 → 產生 `builder/xls-cmake/`(commit 產物;離線端免 bazel)。grpc 服務面以 `patches/xls-grpc-cut.patch` 剪除 |
| binary link 後 module initializer(pass/delay-model 註冊)沒跑 | 物件在 static archive 裡未被引用 → linker 丟棄 | 每個 cc_library 對應 CMake OBJECT 庫,三個 binary 以 `$<TARGET_OBJECTS:>` 直接收物件(無 archive 丟棄問題) |
| `default_pipeline is not registered` / `ALREADY_EXISTS: registered more than once` | 上游 `xls_pass_registry` 巨集把 pipeline txtpb 轉 binpb → embed → ModuleInitializer 註冊;離線端缺這條鏈(或 codegen registry 誤用 optimization 註冊函式) | xls.sh configure 期:protoc --python_out → `tools/xls_txtpb_to_binpb.py` 轉 binpb → emitter 內嵌 → `gen/` 的 pipeline_registration.cc(optimization/codegen 兩種模板,勿混用) |
| 大量 `absl::down_cast` / `StatusOr<T&>` / `MutexLock(Mutex&)` / CHECK on iterator 編譯失敗 | vendored abseil 20250512 vs XLS pin 預期 20260107 的 API 落差(down_cast 移除、StatusOr<T&>/MutexLock ref ctor/非 stream 型別 fallback 是 2026 才有) | 升 abseil 會迫使 protobuf→or-tools→openroad 整條鏈重編,故改 XLS 端:`tools/xls_compat_include/`(include_next 疊加 down_cast)、patches(`xls-statusor-ref`/`xls-strong-ordering`)、MutexLock 取址正規化(xls.sh 內 perl)、abseil.sh install 後補 check_op fallback |
| `OR_PROTO_DLL` 未定義(編 or-tools 的 pb.h) | or-tools 的 pb.h 用該 macro,定義掛在 or-tools target 的 INTERFACE compile definitions;XLS 的 proto 編譯單元直接 include 該 header 但未連 or-tools | 全專案 `add_compile_definitions(OR_PROTO_DLL=)`(非 Windows 即空值;上游 cpp.cmake 同款) |
| estimator model 載入即炸(numpy/scipy) | data-driven op model 在 EstimatorModel 建構時跑曲線擬合(scipy nnls) | vendor 真 numpy 1.26.4(pypkgs setup.py 建置;`distutils shim` + `msvccompiler` stub — 見 builder/pypkgs.sh);scipy 只用 nnls → `tools/xls_pyshim` 純 python Lawson-Hanson。scipy 本體不 vendor |
| xls.sh 逐行讀 TSV manifest 欄位錯位 | bash `IFS=$'\t'` 的 tab 屬 IFS whitespace → 連續 tab(空欄位)被摺成一個分隔符 | 空欄位以 `-` 佔位(永不出現在實值) |
| OpenROAD 讀綜合 netlist:syntax error / DRT-0305 `zero_` GROUND net | XLS codegen 產 Verilog `function`(mul 等)→ yosys 非 SV parse 會留 `16'hxxxx` 死碼與帶 `/` 路徑的跳脫識別字元(reader 不吃;常數 net 被標 GROUND 拒 route) | yosys 綜合:`read_verilog -sv` + `synth` 後接 `opt_clean -purge; rename -enumerate`;尾端 hilomap 照 SERV 慣例 |
| OpenROAD 26Q4 無 `write_gds` 指令、`-Python` 未編 | GDS 輸出只有 C++ API(odb gdsout),無 dbBlock→GDS 轉換、swig 未曝露 | `tools/def2gds.py`:解析 routed DEF(die/pins/NETS routing)直接產 GDSII binary。MVP 邊界:無 std-cell 內部幾何(fixture 無 cell GDS)與 via 切割層,圖層映射 M<n>→100+n |
| bazel `xls_cc_embed_data`(subprocess_helper binary 內嵌)無對應 | 資料來源是 cc_binary 的 bytes(非檔案) | CMake custom command:先建 helper binary 再跑 emitter(`tools/xls_embed_data_emitter.py`,仿上游模板) |
| `xls/common/runfiles`(python)在離線端找不到 runfiles | 上游建置期產生器經 bazel runfiles 取樣板 | `tools/xls_pyshim/python/runfiles.py`:`com_google_xls/<rel>` 對映到建置副本(env XLS_BUILD_SOURCE_ROOT;PYTHONPATH 前置) |
| googleapis/pprof 的 proto 檔(import `google/api/field_behavior.proto`、`proto/profile.proto`) | XLS proto import 三個外部單檔 | 單檔 vendor(vendor.sh 內 pin commit+MANIFEST;field_behavior/pprof)+ 生成編譯 descriptor(descriptor table 需進 binary,由 _collect 對含 proto 的 binary 注入) |
| 全新機器(archive/clone 樹)numpy C-extension 編譯失敗:`fatal error: clip.h: No such file or directory`(darwin 工作樹卻過) | **gitignore-swallow**:numpy sdist 自帶上游 `.gitignore`,規則 `clip.[ch]`、`f2c_*.patch` 等把建置必需檔吞掉 → Phase 5 `git add` 漏 22 檔;darwin 磁碟上檔案還在(解 tar 的殘留)所以蒙混 | vendor 樹 commit 後盤點「磁碟 vs `git ls-files`」數差(`git check-ignore -v` 定位規則),缺檔 `git add -f`;vendor.sh 在 fetch xls/numpy 後 `find -name .gitignore -delete` 防重抓復發。其他樹若磁碟 > 追蹤也要補(xls 的 bazel-bin 產物 5 檔一併補齊) |
| xls configure 炸 `Could NOT find ZLIB`(linux)卻報「xls 完成」,install/smoke 全穿過 | 兩層:(1) `find_package(absl)`→`find_dependency(ZLIB)` — macOS 系統 SDK 有 zlib 蒙混、Linux 裸機無;(2) **`run_component` 的 `( source script ) || { die }` — `||` 左側語境會禁用 errexit(bash 規範:&&/|| 列表中除最後一項外不觸發 set -e),builder 腳本的 `set -e` 整個失效,失敗一路穿透到恆成功的最後一行 | (1) `builder/xls.sh` cmake 加 `-DZLIB_ROOT="$LIBS_ROOT/zlib"`(vendored zlib 本來就在 _libs);(2) `run_component` 改 `set +e`( ... )` + `rc=$?` + `set -e` + 顯式判 rc — 子 shell 不在條件語境,組件腳本的 set -e 才真正生效 |

## repo 佈局/clone 端(減肥;機制見 docs/repo-layout.md)

| 症狀 | 根因 | 修法 |
|---|---|---|
| blob:none partial clone 上跑 `tools/baseline.sh linux`(或任何 `git archive HEAD`)離線卡死/失敗,線上也慢 | `git archive` 要讀全部 blob → 對 promisor 逐批 lazy fetch;離線直接炸 | linux 全測前一次性全量 hydrate:`git sparse-checkout disable && git checkout main`;或放棄 filter,改用 `tools/pack.sh` tarball 搬遷 |
| sparse 樹上 `git diff` / `git blame` / `git show HEAD:<path>` 突然要上網(離線失敗) | 讀到未 checkout 的 blob 觸發 lazy fetch | `baseline.sh local` 已在 sparse 樹直接 die(擋在最前面);要樹外檔案需上網 `git sparse-checkout add <dir>` 一次 |
| 主樹 audit 新增「tracked↔磁碟檔數」檢查誤報差 1-4 檔 | vendor fetch 遺留的**巢狀上游 `.git`** 目錄/檔案(yosys/.git、yosys/abc/.git 等;git 不可能追蹤它們,checkout 樹也不會有) | 磁碟端計數 `-name .git -prune`(audit 已內建);手工比對時同樣要 prune |
| slim 刪 vendor 的 tests/doc 目錄後建置炸(autotools `No rule to make target` / configure 列不出檔) | autotools 專案的 `configure.ac` 常把 tests/doc 的 Makefile 列進 `ac_config_files`、`Makefile.in` 的 `SUBDIRS` 也含它 → 目錄刪了整條規則鏈斷;CMake 專案則要確認目錄真被 `add_subdirectory`/file list 引用 | slim 前先 `grep -n "ac_config_files\|SUBDIRS" <src>/configure*` 與 grep CMakeLists;被綁定的目錄不刪(ngspice tests、swig Examples、readline doc、lemon doc、bison doc 屬這類 — B4 選配不做的原因);刪完跑 audit 的 tracked↔磁碟檔數檢查對齊 |
| ortools slim 刪 examples 後 Linux 全淨樹 configure 炸 `add_subdirectory given source "examples/dotnet" which is not an existing directory`(darwin 溫樹蒙混) | 頂層 `CMakeLists.txt:477-483` 的 `foreach(EXAMPLES …) add_subdirectory(examples/${EXAMPLES})` **無條件執行** — `BUILD_EXAMPLES` option 只閘 CMAKE_DEPENDENT_OPTIONS 子旗標,不閘這段;darwin 的 ortools 早已建好(組件跳過)從未重跑 configure → 溫樹遮蔽 | ortools 只刪 testdata(CMake 零引用)、examples 保留。教訓:「CMake 零引用」檢查必須涵蓋**頂層 CMakeLists 的 add_subdirectory**(不只 target/file list);slim 批次的驗收 = Linux 全淨樹斷網全測,溫樹驗證不算數 |
| prjtrellis 在 git archive 樹(無 .git)+ host 有 git 的環境 configure 後炸 `Cannot find source file … generated/version.cpp`(Linux 容器蒙混) | 上游生成 version.cpp 的條件 =「git 版本變了」`OR NOT GIT_EXECUTABLE`;容器無 git 走後者蒙混,archive 樹 + host git 的組合:git describe 失敗回空字串、LAST 與 CURRENT 同為空 → 兩條件皆 false → configure_file 跳過 → add_executable 找不到版本源檔 | `builder/prjtrellis.sh` configure 前預生成 `build/generated/version.cpp`(中性字串;上游「版本沒變就不重生成」邏輯對預生成檔穩定) |
| 量「squash 上限/HEAD-only pack」怎麼量都 ≈ 全史大小,刪檔完全不動 | `echo HEAD \| git pack-objects --revs` 走**歷史 closure**(`--objects` 語意:所有祖先 commit 的樹都可達)— 刪掉的 blob 經舊 commit 永遠在集合裡;同理 `rev-list --objects HEAD -- <path>` 是歷史行走不是樹快照 | 樹快照才對:`git ls-tree -r -t HEAD \| awk '{print $3}' \| sort -u \| git pack-objects --delta-base-offset`(B1 後實測 494.88→352.53 MiB;squash 真實收益 = 現行 pack − 此數)。head 樹檔數用 `git ls-tree -r HEAD \| wc -l`(非 rev-list) |

## Phase 6(Magic / netgen 物理驗證)

| 症狀 | 根因 | 修法 |
|---|---|---|
| magic configure:`cannot find input file: doc/Makefile.in` | slim 刪了 `magic/doc/`,但 configure 的 `AC_OUTPUT` 列了它(綁建置) | `doc/` 不可刪;只刪 `tests/`、`tcltk/csh/`(vendor.sh 註記) |
| darwin 連結:`_kCFRunLoopDefaultMode` 等 CoreFoundation 符號未解析 | 靜態 `libtcl8.6.a` 的 `tclMacOSXNotify.o` 引用 CoreFoundation(與 yosys/OpenSTA 同坑) | `LDFLAGS="-framework CoreFoundation -framework CoreServices"`(magic / netgen 皆同) |
| `magic` 能跑,但所有指令 `invalid command name "tech"/"box"/"paint"` | binary 經 `MagicTclDir()`(`tcltk/tcldir.h`)用 `$CAD_ROOT/magic/tcl` 找 `magic.tcl` 與 `tclmagic` 函式庫;prefix=/ 時編譯期預設值無效 | builder 把 `bin/{magic,ext2spice,ext2sim}` wrapper 改成以自身位置算 `CAD_ROOT=<prefix>/lib` 並匯出。必須直接重算 — 不可從 `TCL_MAG_DIR` 反推(上游 wrapper 開頭已把 `$CAD_ROOT/magic` 接進去,會多一層) |
| netgen 連結:`_inflate`/`_adler32` 等 zlib 符號未解析 | 靜態 libtcl 含 `Tcl_Zlib*`;`tcltk/Makefile` 連結式為 `${LIB_SPECS} ${LDFLAGS} ${LIBS}`,而 `LIBS += -lm` 接管,configure 的 `LIBS` 進不來 | `-lz` 走 `LDFLAGS`(排在 `-ltcl8.6` 之後) |
| `netgen-lvs -batch < lvs.tcl` 靜默無作用;`-batch lvs.tcl` 報 `invalid command name` | batch 模式不讀 stdin;參數被當 **Tcl 指令** eval | `netgen-lvs -batch source lvs.tcl` |
| netgen:`Device "l" has wrong number of ports for a MOSFET` / `Badly formed line` | netgen 把 SPICE 的 **model 名也註冊成一個 cell**(4 ports);fixture 的 subckt 與 model 同名(皆 `nfet`,subckt 3 ports)→ 誤判 | 版圖 cell / subckt 名不可與任何 model 名相同(fixture 改 `nfet_cell`) |
| `readnet spice a.sp name` → `wrong # args` | 第三個參數是**檔案編號(整數)**,不是名稱 | `readnet spice a.sp 1`;或用簡式 `lvs "a.sp cell" "b.sp cell" "" out.log` |
| LVS:`Netlists match uniquely with port and property errors … tied together (0) vs no connects (1)` | 版圖端 ext2spice 輸出帶 `.global Vdd Gnd`,原理圖端沒有 → bulk 節點的連接類別不一致 | 原理圖網表也加 `.global Vdd Gnd` |
| LVS:`Top level cell failed pin matching` / 版圖 subckt 無參數 | 版圖沒有 port。`label D FreeTech m1` 在無 GUI 字型下失敗(`Unknown vector outline font`);`port D make` 需先有 label | `box …; label D; port make`(label 落在游標 box 並自動貼層;`port make` 作用於游標 box 處的 label)。G 的 label 放電晶體外的純 poly 段 |
| `magic script.tcl` 把腳本當 layout 名載入 | Tcl 模式不吃腳本檔參數 | `magic -dnull -noconsole < script.tcl`(stdin) |
| 違規清單抓得到,`drc count` 卻是 0 | 計數語法是 `drc count total`,且受背景檢查時序影響 | 判定一律 `drc check` 後 `[llength [drc listall why]]` |

## Phase 8(Ibex 基線)

| 症狀 | 根因 | 修法 |
|---|---|---|
| yosys:`ibex_alu.sv:10: syntax error, unexpected TOK_PACKAGESEP`;iverilog 同一行 `syntax error` | 兩者內建 SV 前端不支援 **port / parameter 宣告裡的套件限定型別**(`parameter ibex_pkg::rv32b_e`、`input ibex_pkg::alu_op_e`);去掉 `ibex_pkg::` 前綴也不夠(型別參數本身就不支援)。上游與 ORFS 皆先過 sv2v | Ibex 的 lint / 模擬走 Verilator(唯一吃得下的)。綜合路徑待補現代 SV 前端(`yosys-slang` 或 sv2v)— 見 docs/agent-benchmarks.md §3.3 |
| Verilator:`Package/class for ':: reference' not found: 'prim_cipher_pkg'` / `Reference to 'csr_op_e' before declaration` | 檔案清單順序與缺檔:package 必須先於使用者;`prim_lfsr` 需要 `prim_cipher_pkg` | `tests/ibex/ibex_core.f` 把 package 排最前並列 `prim_cipher_pkg.sv` |
| Verilator:`Can't find definition of scope/variable: 'u_ibex_core'` | `ibex_controller.sv` 的非法指令 `$display` 以向上階層名 `u_ibex_core.hart_id_i` 取 hart id | TB 的 core 實例名必須是 `u_ibex_core` |
| Ibex 不 fetch(`instr_req` 恆 0) | `fetch_enable_i` 認的是 Ibex 自己的 mubi 圖樣 `ibex_pkg::IbexMuBiOn`,不是 `prim_mubi_pkg::MuBi4True` | `.fetch_enable_i(ibex_pkg::IbexMuBiOn)` |
| 執行成非法指令 / 跳回 0x00 | (1) 重置向量 = `boot_addr_i + 0x80`;(2) TB responder 的 `rdata` 做成對「當下位址」的組合邏輯,`rvalid` 到達時核內位址已推進 → 讀到下一筆 | 程式放 0x80;`rdata` 與 `rvalid`、寫入的 `wdata`/`be` 一併在請求當拍暫存 |
| store 寫出 0 而非 42 | Ibex v2.1 起**暫存器檔在 core 外**(`ibex_top` 例化 `ibex_register_file_ff`);只測 `ibex_core` 時 `rf_rdata_*_ecc_i` 得由 TB 接回 | TB 例化 `ibex_register_file_ff`,接 `rf_raddr_*_o` / `rf_waddr_wb_o` / `rf_we_wb_o` / `rf_wdata_wb_ecc_o` |
| TB 記憶體索引錯位 | SV 的加法優先於移位:`a >> 2 + 1` = `a >> 3` | 先算 `RESET_WORD = RESET_VEC >> 2` 再 `+ n` |
| verilator `--binary -j18` / `-j16`:`Invalid option` | `-j` 上限 16,且 5.x 要寫 `-j N`(帶空格) | `IJ=min(NPROC,16)`;`-j "$IJ"` |
| Ibex RTL `include "dv_fcov_macros.svh"` 找不到 | trim 把 `vendor/lowrisc_ip/dv` 整個刪了,但 ibex RTL 依賴 `lowrisc:dv:dv_fcov_macros`(DV_FCOV 宏,非驗證程式) | vendor.sh 刪 dv 後,依 `lowrisc_ip.lock.hjson` 的 pin 從 opentitan 取回 `hw/dv/sv/dv_utils/dv_fcov_macros.svh` 到 `dv/sva/` |

## Phase 7(ORFS + sky130 + KLayout 消費端)

| 症狀 | 根因 | 修法 |
|---|---|---|
| ORFS `make -n all`(乾跑 smoke)在 floorplan 斷鏈:`No rule to make target …/2_1_floorplan.sdc` | ORFS 的步驟副產物(`1_2_yosys.sdc`、`2_1_floorplan.sdc`)沒有獨立 rule — 靠 `do-floorplan` 這種 .phony 編排器**依序執行**時寫上磁碟;`make -n` 不執行 → 副產物不存在 → 依賴圖評估必炸 | 乾跑只 `-n` 到 `.phony` 進入點(`do-1_synth do-gds`);真正的 e2e 驗證放 verify.sh(builder/pdk-sky130.sh 註解有完整說明)|
| `klayout shim: 缺 -r <script>`(ORFS `make gds` 的 merge 步驟必炸)| ORFS 的 `scripts/klayout.sh` **先**跑 `$KLAYOUT_CMD -v` 版本探測、**後**跑 merge;shim 沒支援 `-v` → 探測即死(錯誤訊息誤導向 merge 呼叫);`variables.mk` 解析期也用 `-v` 取版號 | shim 支援 `-v`(輸出 `KLayout <ver> …`,第二欄必為版號 — variables.mk 用 `grep KLayout \| cut -d' ' -f2`);`-zz`/`-nc` 吞掉不轉發(builder/klayout.sh)|
| `sky130hd platform 缺 rcx_patterns.rules`(builder 檢查炸;`find -type f` 卻也沒這檔)| 上游 ORFS 的 `sky130hd/rcx_patterns.rules` 是**跨平台 symlink**(`→ ../sky130hs/rcx_patterns.rules`,hd/hs 共用);外部 repo 只封裝 hd → 解開即懸空;`find -type f` 天生排除 symlink,第一輪盤點因此誤判 | 外部 repo 封裝時以 `sky130hs` 的實體檔原樣取代 symlink(SOURCE.md 註記);盤點樹時 `find -type f -o -type l` |
| netgen 裝置級 LVS 全線 mismatch(dfxtp 等每顆 cell 的 device 對不上)| ORFS platform 的 `cdl/sky130hd.cdl` 把 PDK 的 `special_nfet_01v8`/`special_pfet_01v8_hvt` **改寫成一般 `nfet_01v8`** — 與真實幾何(magic 抽出 `sky130_fd_pr__*`)不符;且 magic 對共用擴散的串疊電晶體用合併多腳裝置表示,CDL 逐一裝置 — 需要 OpenLane 特調 setup 才能裝置級全比 | LVS 走 **gate 級(blackbox)**:兩側 cell 砍成空 subckt + netgen `model blackbox on`、剝頂層 VDD/VSS(magic 電源命名 vs CDL 隱式 net)、濾 tapvpwrvgnd(純 well-tie 無電晶體;ORFS `REMOVE_CELLS_FOR_LEC` 同款)→ `Netlists match uniquely`。配方與已知限制 = tests/orfs/README.md;裝置級 = todo B7 |
| fetch-external.sh `name已: unbound variable` | bash 把 CJK 字元當識別字元:`"$name已"` 被解析成變數 `name已`(set -u 直接炸)| 變數名後接非 ASCII 文字一律 `${name} 已`(花括號隔離)|
| Linux 建 klayout:`import klayout.db` → `ImportError: libexpat.so.1: cannot open shared object file`(darwin 全綠)| manylinux wheel **不捆 expat**(不在 manylinux 白名單)→ 核心模組執行期要系統的 `libexpat.so.1`;裸離線映像無 libexpat1 即炸。darwin 蒙混:wheel 以 install name 指向 macOS 內建 `/usr/lib/libexpat.1.dylib` | vendor expat(builder/expat.sh):static → `_libs/expat`(B5 從源建 CLI 用),**Linux** 另佈 shared `libexpat.so.1` → `stage/lib`(environment/verify.sh 的 `LD_LIBRARY_PATH` 已涵蓋);darwin 刻意不佈(DYLD_LIBRARY_PATH 會反蓋系統版)。**通則:預建二進位的 runtime 依賴要 `ldd` 全數盤點,不能只看 wheel 宣告** |
| Linux 跑 bin/klayout shim:`33: Syntax error: "(" unexpected`(expat 修好後的下一關;darwin 全綠)| 生成的 shim 用 `#!/bin/sh` 卻寫 bash array(`rd_pairs=()`);macOS 的 `/bin/sh` 是 bash(蒙混),Ubuntu 的 `/bin/sh` 是 dash → 直接語法錯 | 生成腳本要嘛**全 POSIX 化**(無 array/無 `local` 外洩),要嘛 shebang 明寫 `#!/usr/bin/env bash`(套件契約本就要求 bash;兩平台皆有)。**通則:builder 生成的 wrapper 一律 `env bash` 起手,除非確定全 POSIX** |
| (A6)ORFS config.mk 解析即炸:`unterminated call to function 'addprefix': missing ')'` | make 把 `#` 當註解,**函式呼叫(`$(shell …)`)內亦然** — `$(shell grep -v '^#' …)` 在 `'^` 處被截行,括號永遠不閉合 | 註解剝除移出 make 檔:builder materialize 時就生成無註解的 `files.f`,config 只寫 `$(shell cat …)`。**通則:make 檔內 `$(shell …)` 命令不含 `#`;要過濾註解就在生成端做** |
| (A6)第二次以後的 materialize:slang 炸 `'dv_fcov_macros.svh': No such file`(首建全綠)| `cp -Rp src dest` 在 **dest 已存在**時把 src「複製進 dest」→ `rtl/rtl/` 巢狀(兩平台 cp 同行為);暖樹重跑才現形 = 潛伏雷 | builder 自有產物目錄(非共用)先 `rm -rf` 再建,builder/orfs.sh 保 idempotent。**通則:建置期複製到可能已存在的目錄前先清;暖樹迭代要對「第二次跑」也驗證** |
| (A6)清單檔全數複製到位仍炸 `'prim_assert_sec_cm.svh': No such file` | 檔案清單(ibex_core.f)只列**編譯單位**;`.svh` 只被 `include` + `-I` 引用,天生不在清單 — 只照清單複製必漏 include 目錄 | include 目錄整棵複製(清單的 superset;多出的模組不在 VERILOG_FILES = 不被 slang 讀取,無副作用)。**通則:filelist 驅動的佈署要連 include 目錄一起,清單≠目錄內容** |
| 長跑(verify/regression 全量,tmux)進行中編輯該腳本並存檔 | bash 對**運行中腳本**的讀取位置對檔案內容位移敏感:跑途中編輯會讓後續讀取錯位到新內容(理論上重複執行/斷行截斷);本次 darwin bash 3.2 對 <30KB 腳本整檔緩衝而倖免(實測 section 線性、新插入塊未被讀入、各 gate 只出現一次),但這是平台/緩衝巧合不是保證 | 長跑進行中**絕不改動正在執行的腳本**;變更留給下一輪跑。汙染判斷:`grep '<新 gate 文字>' <log>`(命中 = 已讀入,該輪結果不可信)+ 各 gate 在 log 只該出現一次 |
| (E4a)setuptools PEP-517 建置全炸 `error: invalid command 'egg_info'`(direct `setup.py install` 卻一路全綠)| pypkgs 的 setuptools 是**複製式安裝**(只 copy 套件目錄 + 手寫一行 METADATA)→ dist-info 的 **entry_points.txt 缺失** → `distutils.commands` 群(egg_info/bdist_wheel/build_ext…)全部查不到;`setup.py install` 直呼路徑不走 entry-point 查表,所以 cocotb 1.9 以來從未現形 | pypkgs.sh 從 sdist 的 `setuptools.egg-info/` 補回 dist-info 檔。**通則:複製式安裝要盤點「該套件的註冊機制」(entry_points/.pth/console scripts),不只 copy 模組目錄** |
| (E4a)iniconfig/pluggy build 失敗;pyproject license classifier 觸發 `InvalidConfigError` | 兩層:①pytest-dev 家族 setup.py 用 `use_scm_version`,setuptools-scm 不在 → version 無解 → egg_info 死;②setuptools 79 強制 PEP 639,pyproject `[project] classifiers` 帶「License :: OSI Approved :: …」即拒(setup.cfg classifiers 不在此路)| vendor setuptools-scm(setuptools_scm 自身另有 dynamic-version 自舉悖論 → 副本 patch 成 static version);license classifier 行在 prepare_src 副本上 sed 移除。**通則:挑純 python 依賴版本時先看 build backend 與版本機制(scm/hatch-vcs/flit),不是只看功能** |
| 換 base 映像測第三平台:`IMAGE=ubuntu:22.04 tools/test-linux-docker.sh` 跑完發現根本沒用 22.04 | `STAGED` 寫死(如 `oss-eda-ubuntu-prereq:5`)且該映像已存在 → 階段一整段被 `if ! docker image inspect` 跳過,`IMAGE` 環境變數無人消費 — 用 24.04 基底測了全程而不自知 | STAGED 改可覆寫(`STAGED="${STAGED:-…}"`)+ **IMAGE/STAGED 永遠成對給**;新變體映像用自家 tag(`-u22gcc13:1`、`-u22:1`),撞既有 tag = 階段一被跳過 |
| u22+gcc13 映像產製三連炸:`add-apt-repository` 起不來(gpg-agent 缺);`update-alternatives: alternative c++ can't be slave of cc`;裝完 PPA 映像內多出 python3(階段二前置檢查會 exit 3,契約破壞)| ①最小 base 映像無 gnupg ②Debian alternatives:c++/cc 已是 master,不能當別人的 slave ③software-properties-common 以 python3 實作,apt 依賴自動拖進 python3 | ①前置 apt 補 gnupg ②cc/c++/gcc/g++ 各自 `--install <link> <name> <target> 100` 加高優先項(master 各自註冊,不互當 slave)③PPA + gcc 裝完後 `apt-get purge python3 && apt-get autoremove --purge`(gcc 本身不依賴 python),腳本尾端斷言 python3 不存在。完整配方 = `.agents/skills/eda-linux-docker/make-u22gcc13-image.sh`(進 commit,`--force` 可從頭重建)|
| (u22gcc13 標準樹首跑)magic 全炸:`/bin/bash: line 1: 0: command not found`、生成 `defs.mak` 的 `CC = 0 gcc`,且 configure 特徵檢測全退化(SIZEOF_VOID_P=0/WORDS_BIGENDIAN=1/`-Dinline=`)| 驅動層把迭代旗標 export 成泛用名 **`CCACHE=0`** 進容器 → magic 的 configure 有 ccache 整合(`AC_CHECK_PROG(CCACHE,…)` + `CC="$CCACHE $CC"`),autoconf 的 prog 檢查展開含「Let the user override the test」— **優先採用環境既有的同名變數** → CCACHE=0 被當成 ccache 程式名接到 CC 開頭;u24 歷史綠燈沒事,因為該 export 是輪內 prototype 新加 | 旗標改名 **`USE_CCACHE`**(前綴化,不佔泛用名)。**通則:export 進建置環境的旗標絕不用 CCACHE/CC/CXX/LD/RANLIB 這類 vendored configure 會消費的泛用名 — autoconf 的 prog 檢查一律吃同名 env override**;症狀辨識:命令開頭多出莫名 token(如 `0`)+ 特徵檢測值全是 fallback = 某個 env var 被當成了別的東西 |
| (u22gcc13 標準樹首跑)fresh 冷樹 verify 的 cocotb 閘炸:`Unable to find a 'libcocotbvpi_icarus.vpi' module`(暖樹全綠)| cocotb 1.9.2 經 `setup.py install`(setuptools 79)落成 **`.egg` 目錄**;但 `verify.sh` 的閘用 `-M "$SITE/cocotb/libs"` 找 flat 佈局 — `git archive` 冷樹只有 egg → `-M` 落空。u24 暖樹有**舊時代的 flat 安裝殘留**掩護 → 「暖樹綠燈」不代表 fresh 樹會過(與 slim 雷同型:暖樹不算數)| `builder/pypkgs.sh` cocotb 安裝後補 site 層相容連結 `$SITE/cocotb → cocotb-*.egg/cocotb`(相對連結,搬遷安全)。**通則:任何「驗證腳本依賴安裝佈局」的閘,fresh 冷樹要單獨驗一次 — 暖樹殘留會掩護佈局回歸** |

## slim 規則的潛伏雷(2026-12-13 Linux fresh-tree 抓到)

| 症狀 | 根因 | 修法 |
|---|---|---|
| 全新樹建 pypkgs:`error: package directory 'Cython/Tests' does not exist`(darwin 暖樹全綠) | 既有 slim 規則刪了 `vendor/src/cython/Cython/Tests/`(package `Cython.Tests`),但 `setup.py` 的 `packages` 綁定它。刪除早已進 commit,暖樹(python 生態早已建好)永不重跑 → 潛伏到下一次 fresh build | 還原 `Cython/Tests/`(sdist 原檔);只刪頂層 `Tests/`(測試腳本)與 `Demos/`。**通則:每條 slim 規則都要有「刪後的 fresh-tree 建置」背書**,暖樹驗證不算 |
| 全新樹建 numpy:`ValueError: 'numpy/array_api/tests' is not a directory` | 同上:slim 規則 `find numpy -name tests -exec rm` 刪了全部 tests/,但 15 個子套件的 `setup.py` 以 `add_subpackage('tests')` 綁定(共 ~7 MB,幾乎全是 .py) | 還原被綁定的 15 個 tests/(白名單寫在 vendor.sh 的 `NUMPY_KEEP_TESTS`),其餘照刪 |
| 還原後容器仍報同一錯(`'numpy/array_api/tests' is not a directory`) | 還原時路徑少一層:fetch_tar 會剝掉 tarball 根目錄(`numpy-1.26.4/`),sdist 的 `numpy/array_api/…` 對應 vendor 的 `vendor/src/numpy/numpy/array_api/…`;複製迴圈寫成 `vendor/src/numpy/array_api/…` → 檔案落在不存在的假層,`find -name tests` 數到 15 個也未察覺 | `git mv` 到 `vendor/src/numpy/numpy/<sub>/tests`;**通則:寫 vendor 路徑時先 `ls vendor/src/<name>/` 確認剝層後的實際佈局,不要照 sdist 內部路徑類推** |
| macOS 上「還原」目錄後 git 內容還是不對 | macOS 檔案系統大小寫不敏感:`Tests`/`tests` 是同一個目錄,`find -name`/`cp`/`rm` 的結果與 Linux 不同(本輪第一個修法就是這樣做出錯的 commit,已退回) | 改 vendor 樹的目錄名或補目錄後,一律以 `git ls-tree -r --name-only HEAD` 的**索引視圖**驗證,不以 `ls` 為準;並在 Linux fresh tree 實建 |

| 重跑 `tools/vendor.sh` 後 6 個已追蹤檔被刪(boost `tools/litre/*`、ortools `examples/python/testdata/*`) | 樹裡有既有 slim 規則「該刪而未刪」的殘留;重跑就套用 | 當下還原(保持與已驗收 commit 一致);要真套用須另開 commit + fresh-tree 驗證 |

## Benchmark harness 與 klayout CLI(2026-12-13 AB2/AB3/AB4/B5)

| 症狀 | 根因 | 修法 |
|---|---|---|
| sweep 進度行寫 `python3 ab.py … \| head -1` → sweep 在某題後整批死、孤兒 vvp 永掛吃滿 CPU | `head -1` 拿到首行就退出 → ab.py 寫第二行吃 SIGPIPE 被殺 → **timeout 監管者(ab.py subprocess.run timeout)跟著消失**,verifier 裡的 vvp 變孤兒;進度管線的早退 = 殺監管者 | 長跑進度行**不得對帶 timeout 責任的行程用 head/grep 早退**:全輸出導 detail log,進度行由外層 shell 自印(鐵則 5 的 SIGPIPE 面在此的新變體:受害的不是產能端而是監管端)|
| mac 上 `grep -E '\s'` 全空(bad config 白名單檢查放行一切)| BSD grep 的 ERE 不支援 `\s`(Linux GNU grep 支援)→ 同一 verifier 兩平台行為分歧 | POSIX 字元類 `[[:space:]]` 全庫通用;**驗證「拒收路徑」時要看它真的拒了**(bad fixture 煙囪)|
| calib 函式 `mkdir sol-$2` 但檔案建在 `sol-$3` → solution 永遠空目錄、validity 全 FAIL | shell 變數錯位($2=label vs $3=dir)在 wrapper 層;錯誤呈現 = 離行為一層的 validity,真兇難一眼見 | 多參數 wrapper 的路徑變數單一來源化;`bash -x` 追函式級展開最快 |
| klayout `./build.sh -without-qt` 全綠但**沒有 `klayout` 執行檔**(只有 libs/pymod/strm*)| 0.30.14 的 `src/klayout.pro` 把 `klayout_main` 關在 `!equals(HAVE_QT,"0")` 內;`.lydrc/.lylvs` 的 drc/lvs DSL 引擎也被 `HAVE_RUBY` 開關控 — **without-qt = 沒有 CLI 本體**,wheel 只有 python 模組 | CLI binary 要 **Qt 全建**(qmake 當 Makefile 產生器,即使 batch 用途)+ brew ruby(drc/lvs)+ libgit2(tlGit.h);`-noruby/-nolibgit2` 可關 |
| ORFS 自建題的 base config 拿掉 `OPENROAD_HIERARCHICAL = 1` → synth_odb `load_design` 即炸 "SWAP_ARITH_OPERATORS require OPENROAD_HIERARCHICAL" | ORFS 原 gcd config 的 `SWAP_ARITH_OPERATORS = 1` 隱含依賴 `OPENROAD_HIERARCHICAL`;抄變數面時漏了隱含伴 | 從上游 config 裁變數時連隱含伴一起搬;錯誤訊息本身有講依賴,讀到就能修 |
| ADB verify.py 的 `run_point` 替換鍵寫成裸模型路徑 → bench 變 `.lib .lib "…" tt tt`、ngspice "Could not find library file .lib" | str.replace 的**鍵 = bench 原文**(完整 `.lib "…" tt` 指令),只替換路徑子字串會殘留外層指令殼 | 文本替換的 key = 整行指令;改動處以「轉錄改動」註解(ADB checks.py 慣例)|

| 部署出的 klayout binary 直接跑 = dyld `Library not loaded: @rpath/…` 立炸 | 源建產物兩層雷:①klayout 的 install name 是**裸相對名**(`libklayout_tl.0.dylib`,無 `@rpath` 前綴)— dyld 對裸名不走 rpath 搜尋;②本體在 `klayout.app/Contents/MacOS/`,rpath 字串 `@loader_path/../lib` 依「最終落點」解析 — 鏡像只放 `bin/` 一層 = `../lib` 不存在 | 佈署 = 自含兩層布局(`bin/` wrapper+本體+db_plugins、`lib/` dylib+libpython);全數 `install_name_tool -id/-change` 改 `@rpath/<name>` + `codesign -f -s -` 重簽;wrapper 帶 `DYLD_LIBRARY_PATH` 兜底 + `PYTHONHOME` 自動帶位。配方已固化 = `tools/make_klayout_cli.sh` |
| harness 超時判 FAIL 後,模擬孤兒繼續燒 CPU(實害:vvp 孤兒 3 小時)| `subprocess.run(timeout=…)` 只殺**直屬 child**(verifier bash);bash 死後孫代(vvp)被 init 收養 = 超時監管形同虛設 | `Popen(start_new_session=True)` + 超時時 `os.killpg(pgid, SIGKILL)` 收整棵樹,再 `communicate(timeout=10)` 收屍(ab.py `_kill_process_group`;run/verify 兩路都套)。實證:gcd_0023 × 8s 預算 → 「行程群組已終止」+ 零殘留 vvp |
| `python3 -u ab.py run … \| head -1` 炸未捕獲 `BrokenPipeError`(PASS 解誤返 rc=1;無產物 run 跳過 `_verify_pipeline` 漏落 `result.json`);或 `ab.py` 收 `SIGTERM` 留孤兒 `vvp` | Python 預設將 `SIGPIPE` 轉 `BrokenPipeError` 異常(且 shutdown flush 未關斷的 stdout 會再噴 exit 120);`ab.py` 原僅在 `TimeoutExpired` 呼叫 `_kill_process_group`,未蓋 `SIGTERM`/`BaseException` | `ab.py` 統一改走 `_safe_print`(捕 `BrokenPipeError` 後 `os.dup2(/dev/null, 1)` 防 shutdown 殘錯)+ 註冊 `SIGTERM` handler 轉 `SystemExit` 觸發 `except BaseException:` 整組收屍(已進 verify SL1 chaos 閘①④覆蓋) |
| macOS `TMPDIR="$D" mktemp -d` 仍建在 `/var/folders/…`(SIGKILL 跳過 EXIT trap 留系統暫存殘骸);bash 3.2 + `set -u` 連讀 `${PIPESTATUS[0]}` 與 `${PIPESTATUS[1]}` 報 `unbound variable` | macOS 無模板 `mktemp -d` 走 `confstr(_CS_DARWIN_USER_TEMP_DIR)` 忽略 `TMPDIR`;bash 任何賦值語句都會重置 `PIPESTATUS` 成單元素陣列 | `mktemp -d "${TMPDIR:-/tmp}/ab-sim.XXXXXX"`(顯式模板雙平台皆吃 `TMPDIR`,見 `sim-iverilog.sh`);擷取多段管線退出碼須一次拷貝 `ps=("${PIPESTATUS[@]}")` |
| `pypkgs` 82s **無聲死**(零 error 行;linux 冷建 2026-12-14;`bash -x` trace 尾停在 `egg_dir=` 賦值)| `var="$(ls -d "$SITE"/cocotb-*.egg 2>/dev/null \| head -1)"` 在**平鋪直裝路徑**(無 .egg)下 glob 無匹配 → ls rc=2;common.sh 的 **pipefail** 讓管線 rc=2 → 賦值 rc=2 → `set -e` 殺 — 而 ls 的 stderr 已被 `2>/dev/null` 棄 → 零訊息。鐵則 5 的反面雷:不只 `grep -q`,**`ls -d glob*` 無匹配**同樣是管線早退炸點;兩種防禦修法(平鋪旗標 / egg-symlink)合併後,「A 修法的成功路徑」恰好踩進「B 防禦段」= 交互雷 | 管線收尾 `|| true`(pypkgs.sh egg_dir 段);同型 `NUMPY_LIB="$(ls -d …* \| head -1)"` 一併補防禦 + 顯式空值檢查(空即報錯不靜默)。通則:**pipefail 腳本內凡 `var="$(cmd … \| head -1)"` 形態,收尾一律 `\|\| true` + 空值檢查**;無聲死診斷 = `bash -x` trace 尾(需同進程 `source` common.sh 後再 source 組件腳本,`bash script` 起新進程會丟函式)|
| linux 容器全量建置 `-j18` 隨機炸 `c++: fatal error: Killed signal terminated program cc1plus`(openroad 暖重跑 89% 處;2026-12-14)| OrbStack 的 docker VM 記憶體上限 **15.66GiB**(128G 主機;`docker info` Total Memory)— openroad 大 TU(RecoverPower.cc 等)× 18 並行的 cc1plus 峰值超限 → kernel OOM kill;冷建當輪過關 = 峰值恰低於閾值的運氣,暖重跑(增量順序不同)撞上 | `BUILD_NPROC=<n>` passthrough 進容器(`test-linux-docker.sh` 新增 `-e NPROC=…`;NPROC=9 實證全綠);根治 = 調高 OrbStack VM 記憶體上限(主機 128G,現僅用 ~1/8)|
| verify gate **負載下才炸的競速型假綠**(2026-12-15:agentbench selftest 在 verify 全量紅、單跑與手動重跑全綠;log **0 byte**、die 沒到、無任何訊息)| `CVDP_TP=$(ls -d …/cvdp/*/ \| head -1)`:glob 268 目錄但輸出 ~11KB < pipe buffer(64KB)— 空載時 ls 一口氣寫完先退出 → rc 0;**機器負載重時 ls 變慢,head 讀完首行就退 → ls 對已關 pipe 寫吃 SIGPIPE(141)** → pipefail 讓賦值 rc≠0 → `set -e` 無聲殺。鐵則 5 家族的第三個變種:炸不炸由「產能端 vs 消費端的賽跑」決定,**單跑重跑通過 = 假綠不是反證**(競速只在負載下輸)| 同「pypkgs egg_dir」列的通則:`var="$(cmd \| head)"` 形態禁用 — 改單行程不走 pipe(python glob+sorted[0] 同時取樣本與抽名);診斷特徵:gate log **0 byte** + verify 全量紅/單跑綠的組合,先查 pipe 競速 |
| CVDP 產生器的 parametrize sweep 靜默消失:40 題只測函式簽名預設(7 題的 build 落在 width=0 的退化組態)、6 題被誤拒 `bad_params`;萃取器改了 4 輪、肉眼審都沒發現(self-improve-plan §1.2 F1)| `re.search` 只看第一個 decorator,且 `_lits` 沒去方括號 — `[4,6,8]` 被切成 `['[4','6','8]']` → 非整數 → 靜默當作「無 sweep」;萃取器沒有任何單元樣本 | 去括號後切頂層逗號、逐 decorator 一維度取笛卡兒積;**萃取器單元自檢恆開**(34 個合成 runner 樣本 + 突變測試 7/7 攔截,不過即中止)。正則萃取器沒有樣本 = 沒有完備性可言 |
| 上游「最小值 + 預設值 + 隨機」清單 `x = [2] + [4] + [random…]` 被轉錄成只測 2(16qam_0001:文件寫 `N=4`、task.yaml 實為 `N=2`),NONDET 也漏判 | `\[([^\]]*)\]` 在第一個 `]` 就截斷 → 只拿到首段 list literal | 右值以頂層 `+` 逐段解析:決定性前綴照收(= sweep)、隨機尾段記為已記差異、不隨機卻解不出 → 拒收 |
| class `tb-fail` 的題其實**永遠不可過**:`manchester_enc_0005` 的 `FAIL tests=1 failures=1` 是 TB 自己 `json.loads(os.getenv("TEST_SEQUENCE"))` 的 TypeError | ① 產生器規則 5 把 runner 的 `os.environ[X] = …` 當「可匯出」,但 cocotb2 driver 根本不匯出;② cocotb 把測試內任何 Python 例外都記成 failure → `tests>0` 就被判 tb-fail(算到 agent 頭上)| 白名單只認 driver 真的匯出的面(靜態 params 同名 / `PARAM_` 前綴),其餘無預設讀取 → `tb_env_gap` 拒收;**看 log 的例外型別,別只看 class** |
| cocotb2 sweep 題的 TB 讀 `PARAM_<鍵>` 拿不到當輪 build 值(cont_adder_0023:`ACCUM_MODE=1` 的 build 配到 mode 0 的期待)| `cocotb2.sh` 的 `run_once` 一律 `export_env(None)` — 只匯出靜態 params;sweep 鍵既不匯出同名也不匯出 `PARAM_` 前綴(2026-12-14 實測)| 產生器側:被 TB 以 env 讀的鍵不得為 sweep 鍵(有整數預設值 → 坍縮為單一組態;無 → 拒收)。verifier 端根治 = `export_env` 帶當輪 build_params(本輪未動 verifier,待決)|
| verifier 以 `test_*.py` glob 取模組 ≠ 官方 `.env MODULE`:多跑上游不執行的 test 檔;TB 的 `import test_runner` 缺模組 → harness-error,而把上游 `test_runner.py` 原文放進 private/tb **還是炸** | glob =「目錄裡有什麼就跑什麼」;`test_runner.py` 也符合 glob → 被當 test module import,其模組層 `os.getenv("VERILOG_SOURCES").split()` 立即 AttributeError(實測仍 `FAIL tests=0`)| 模組面 = MODULE(MODULE 外的 test 檔不複製);`import test_runner` 僅在「未使用成員」時以 **package** shim 滿足(`test_runner/__init__.py` 不符 `test_*.py`,上游 MODULE 清單不變)|
| 就地重生 pack 後修復沒生效:`test_ring.py`、`public/src/dual_port_memory.sv` 仍在(新產生器已不輸出),stub 重跑還是舊 class | 產生器只覆寫「本輪會輸出的檔」;舊版輸出、本輪不再輸出的檔永遠殘留,殘留的 `test_*.py` 仍被 verifier glob 吃到 | 逐題原子替換(寫 `.tmp` → 舊目錄改名 → 換入 → 刪舊)+ 清除未取題目目錄;驗收 = 正式 pack 對「全新目錄重生」逐檔零差 |
| cocotb 2.0 的 TB 在模擬器外做動態 import 有假陽性:`cannot import name 'Edge' from partially initialized module 'cocotb._gpi_trigger'`(2/209)| 直接 import test module 時,`cocotb.triggers` 的循環 import 在無模擬器環境現形;模擬器內 cocotb 早已完成初始化 | 先 `import cocotb, cocotb.triggers` 暖機再 import test module(= 模擬器內的實際順序)→ 0 假陽性;只把 `ModuleNotFoundError` 判為缺模組 |
| 自檢把 4 題誤判 reject:比對 iverilog `parameter … not found` 的 regex 永遠不中 | iverilog 該訊息的引號是**兩個 ASCII backtick**(``parameter `X` not found``),終端機渲染讓收尾看起來像 `'` → 手寫 pattern 以 `'` 收尾 | 以位元組印出 log 行再寫 pattern(或沿用 ab.py `_COMPILE_ERR_RE` 的 `` `[^`]+` `` 形)|
| 診斷腳本 `source builder/common.sh` 後無聲結束、零輸出 | common.sh 的 `set -euo pipefail` 進了呼叫腳本;`ab.py` 對 FAIL 題回 rc=1 → `set -e` 直接殺掉腳本 | source 後補 `set +e +o pipefail`,或以 `cmd \|\| rc=$?` 接預期中的非零退出 |
| 任務書指定的實物證據 `_builds/ab2-full/sweep1/…` 不在樹裡 | 診斷產物放在 gitignored 目錄、文件只記路徑 → 換 session / 清樹後不可考 | 修前基準改以 `git archive HEAD <pack> \| tar -x` 取 pristine pack 現場重跑(可重現);要留證的 log 複製到會被保存的位置 |
| SL3 評估器把上游指派拿去 eval 直接語法錯:幾乎每行都帶行尾 `# 註解` | `_rhs()` 的回傳值含行尾註解原文;eval 前沒剝 | 定義表全程在去註解碼上計算(`_nocomment` 後再切塊;`_rhs` 邏輯不動)|
| 衍生 sweep 鍵算成 0(例:`ADDR_WIDTH = ceil(log2(DATA_WIDTH))` 得 ADDR_WIDTH=0)| sweep 變數在函式簽名帶預設值(`DATA_WIDTH: int = 0`)→ literal 路徑把它當「靜態可解」,依賴它的衍生鍵以 0 計 | sweep 變數**即使有簽名預設也優先視為依賴葉**(逐組態帶值);literal 預設只留給真靜態名 |
| seeded 展開的清單含重複組態時,抽樣值被合併(10 組態相異僅 6,照官方應逐次重抽)| memo 以 `(運算式, 組態)` 為鍵 → 同組態第二次出現命中快取,不重抽 rng | memo 鍵加叫用序(`'#inv'` 非識別字、不可能被引用)→ 重複組態也逐次抽(官方每次叫用 test 都重抽)|
| tmux/新 shell 裡跑 CVDP sweep,大量題 class 變 harness-error(SL2 首輪實測 64 題)| 新 shell 沒有 stage 環境:ab.py 呼叫的 cocotb2 verifier 找不到 `vvp`/`iverilog`/stage python(LD 缺)→ verifier 全炸 = **harness-error 桶被汙染,分數面整批作廢** | 跑 sweep 前必 `export PATH="$PWD/output/stage/bin:$PATH"` + `export LD_LIBRARY_PATH="$PWD/output/stage/lib${LD_LIBRARY_PATH:+:$LD_LIBRARY_PATH}"`(tmux 每個新 session 都要;單題驗證同理)|
| `sweep --roots tools/agentbench/taskpack/…`(相對路徑)後 3 題變 harness-error / compile-error(`cp: …/public/deps/…sv: No such file`);同一 stub 指令用預設絕對 roots 零差 — SL4 A/B 才現形 | `_find_packs` 把 roots 原樣串成 pack 路徑 → 相對;`AB_SRCS`(固定依賴源)跟著相對,而 verifier 的 cwd 是 rundir。`AB_TB` 早有絕對化、`AB_SRCS` 漏了 | pack 路徑一律絕對化 + `AB_SRCS` 絕對化(`8c7ba91ba`);selftest 第 12 斷言 = 相對 `--roots` × 帶 `srcs` 的題必須是 tb-fail。教訓:**A/B 的 B 面換一種呼叫方式再跑一次**(絕對 / 相對 roots),單一呼叫方式會把呼叫端的假設一起複製、抓不到路徑類 bug |
| `ab.py check`(AB5 污染檢查)拿去掃 agent 的交付與自備 TB,報數十筆「私有識別字外洩」,逐筆看全不是洩漏 | **結構性誤報**:題目模組名 = synth 面 `private/face/before/<top>.sv` 的檔名 stem;測例函數名 = hidden TB 的檔名 stem(assert 級回饋通道本來就會給)。`check` 的設計對象是 taskpack,不是 agent 產品 | agent 產品的洩漏稽核改看「私有專有詞」= 只存在於私有 TB、且不在公開面 / 回饋 / 上一輪交付 / 題目宣告(top、埠)的識別字有沒有出現在交付裡(runner 端 `tl_leak_audit.py`;toolloop-1 = 0,4 筆通用詞命中皆為 `$display` 字串)|
| 以 `rc == 1` 判 iverilog 失敗會漏:`selfcheck.jsonl` 裡出現 `rc: 28` / `rc: 62`,看起來像異常碼 | iverilog 的 exit status = **錯誤個數**(28 個 syntax error ↔ rc 28),不是 0/1;`$fatal` 的 vvp 才是 1 | 判失敗一律 `rc != 0`;記錄欄位的語義寫進契約(README「log 欄位」),不要讓讀表的人猜 |
| ADB(Analog Design Bench)官方參考解在離線端 FAIL:ngspice `Could not find include file /app/circuit.spi`,正控 0 秒死 | 官方 verifier 在容器內跑,deck 裡的設計 include **靠容器檔案系統解析**,程式裡根本沒有對應的文字替換(先前手工轉錄那 2 題是另外加了替換鍵) | 不回頭改官方 verify 的語義,在**工具邊界**補解析層:`verifiers/adb/ngspice` shim 於交給真 ngspice 前遞迴改寫沙箱內 deck 的容器路徑(`adb_deckfix.py`;stage PDK 樹與交付網表絕不改;改寫表外的容器路徑 fail-closed) |
| ADB 轉錄後 corner 替換**靜默失效**(`.lib` 行沒換成 ss/ff corner)、正控全錯但無任何錯誤訊息 | **容器路徑常量有雙重身分**:同一個名字既是 bench 原文的替換鍵(needle:dict key / `.replace` 舊值 / `re.*` pattern)又是檔案路徑;容器內兩者字串相同所以沒事,「按常量位置」改寫會把 needle 也改成 host 路徑 → 對不上 bench 原文 | 按**使用位置**分角色(`adb_transcribe.py` AST 分析):定義與路徑位置 → host 運算式;needle 位置的名稱使用 → 換回容器路徑字面值。教訓:語義正確性不能只靠殘路徑掃描,要有**雙向動態自檢**(官方解必 PASS + starter 必 FAIL)才會現形 |
| 路徑改寫後指向根目錄:`FileNotFoundError: '/benches/tb_op.spi'` | `os.path.join(base, "/x")` 的第二段是絕對路徑 → base 被整個丟掉(Python 語義,不是 bug) | 產生 join 運算式前把相對段去掉頭斜線;轉錄器自檢立「join 保留 base」斷言 |
| 路徑改寫後 Python 語法炸(`Perhaps you forgot a comma?`),只在少數題出現 | 隱式字串串接**跨行**(`"…/libs.tech/ngspice/"` 換行接 `"xxx.model.spice"`)→ 常量節點橫跨兩行,逐行切片拿 end_col_offset 切到下一行 | 以**全檔絕對 byte 偏移**收集全部 (start, end, 替換文字),由後至前一次套用;偏移用 UTF-8 byte(與 ast 一致,中文註解同行也不會錯位) |
| gate 腳本改寫後 `.spiceinit` 寫到 `$HOME.spiceinit`(HOME 的同層檔) | 改寫表根寫成 `/root/`(含尾斜線),子路徑 `.spiceinit` 前的 `/` 被根吃掉 | 根表統一**不含尾斜線**,子路徑保留頭斜線 → `"$ADB_HOME"/.spiceinit`;`/tmp` 同 |
| 轉錄後的 gate 腳本 `unexpected EOF while looking for matching '` | 單引號段內要展開變數得「閉單引號 + "$VAR" + 重開單引號」;段首的開引號已由主迴圈輸出,省略先閉就變成未閉合 | 段一律先閉再展開(段首時主迴圈省去「開即閉」的空字串);全量 `sh -n` + `bash -n` 複檢寫進自檢 |
| ADB verifier 拋例外被歸成 tb-fail(分數面看起來像 agent 的錯) | 官方 test.sh 的 EXIT trap 會在例外後補寫 fail-closed 零 reward → reward.json 存在 → 判成正常 FAIL | 官方 verifier 對壞網表是 fail-closed **不拋例外**;log 出現 `Traceback` = 量測管線異常 → `HARNESS`(harness-error),不記分 |
| 來源快取少了各題 starter 的說明檔,產生出的 pack 也跟著少 | `rsync --exclude 'README.md'` 未錨定 → basename 樣式比對**所有**子目錄 | exclude 一律錨定(`/README.md`);快取建好後 `find … -name README.md` 對照來源計數 |
| 普查腳本回報 60 個「模組名不符」,實際 0 個 | zsh 迴圈:`"\b"` 在雙引號內是 backspace 字元、含空白的路徑被 word-split、grep 實為 ugrep | 跨平台普查一律用 python(`re` + `os.walk`),不用 shell 迴圈對使用者資料路徑分詞 |
| iverilog 跑官方給 vcs 的 TB:TB 無 `` `timescale ``、DUT 自帶 → 時間單位差 1000 倍,功能對也判 FAIL | 官方以 `vcs -timescale=1ns/1ns` 統一預設;iverilog 沒有對應旗標,無指令的模組吃 1s 預設 | 一個只含 `` `timescale 1ns/1ns `` 的前導源檔以 task.yaml `srcs` 編在 TB 之前(`sim-iverilog.sh` 的 `AB_SRCS` 前導語義) |
| 轉錄器 S0 自檢紅了 10 條,產物其實是對的 | **斷言自己寫錯**:跳脫字元數(原始字串內的雙反斜線)、編輯數誤算、斷言寫成另一種設計(逐使用點改寫 vs 定義改寫) | 先分「產品壞」還是「斷言壞」:逐條印實際產物比對,再修;斷言與實作同一輪寫時尤其要目視產物(diff 原始檔對產物)— 本輪三個真 bug(join 丟 base、f-string 吃斜線、引號未閉)全是目視抓的 |
| ADB 官方解整題瞬間全敗(`runs=161 failed=161 wall=0.04s`),其餘 49 題正常 | 容器路徑常量的**第三種 needle 形態**:常量寫在 f-string 內、f-string 當 needle 傳進 helper(`replace_once(text, old, new)`)— 語法上不是 `.replace` 首參 / dict key / `in` 左側,角色分析漏掉 → `old` 變成 host 路徑,模板 `.spi` 仍是容器路徑 → 「剛好一個字面」計數 0 | helper 引數位置的 **deck 指引形態** f-string(`.include "{X}"` / `.lib "{X}" sec`)整個當 needle(名稱使用 → 容器路徑字面值;字面段原文);引數位置帶文字標記的其他形態 → 拒收(fail-closed);純路徑拼接(`open(f"{ROOT}/x")`)不受影響。保留沙箱重跑、讀逐 run 診斷才看得到(`out/reports/*/timings-and-measures.csv` 的 diagnostic 欄)|
| 官方解只在**邊際**檢查不過(MC worst 38.62dB vs 官方 40.38dB、limit 40;另一題 DC 解落到另一態);照 provenance(`ngspice_version: 46`)建了 ngspice-46 重跑 — **數值一模一樣** | 不是版本:macOS 的 libc 亂數流(`.option seed=` 的 MC 樣本)與 libm 收斂路徑和官方 Linux/glibc 不同;同一份 pack 丟進 Linux 斷網容器就 PASS(11/11、5/5、6/6)。provenance 的版本欄只是「跟 suite 不同」的線索,不是因果 | 正控失敗先做階梯對照:① 保留沙箱看逐 run 診斷(排除轉錯)② 同 binary 換平台(Linux 容器)③ 同平台換版本 ④ 查官方 binary 連結庫;結論寫進轉錄器的動態拒收表(`DYNAMIC_REJECT`:原因 + 適用平台 + 證據),`--selftest` 驗表仍新鮮。**去處依「只差在平台」與否分流**:只在平台數值上不可比 → 題目照收、task.yaml 標 `platforms: [linux]`(`PLATFORM_ONLY` 表 + harness 平台閘:其他平台 SKIP rc 3 不計分、agent 不執行;自檢 = 非支援平台預設必 SKIP、`--allow-platform` 強制評分時正控必仍 FAIL,還過 = 限定過期 → 除名);其他原因 → `DYNAMIC_REJECT` 不產出 |
| 頻譜類檢查兩平台、兩版本都異常且數值固定(spur −6.35dBc vs 官方 −32.7;IM3 slope 1.01 vs 官方 1.9–2.1) | **建置組態**:官方 ngspice binary 連 `libfftw3.so.3`(`fft` 指令走 FFTW,另帶 libgomp);本 suite 的 ngspice 無 FFTW → 內建 FFT,`specwindow=none` 矩形窗下的洩漏 / 補點行為不同 | `strings <binary> \| grep -i fftw` 對照兩邊連結庫;缺口在工具鏈 → 記為待辦(vendor fftw + `--enable-fftw`),缺口在工具鏈 → **補齊組態後回收**(2026-12-17 落地:vendor fftw 3.3.11〔`builder/fftw.sh`〕+ ngspice `--with-fftw3`,官方解 7/7 且確定性檢查與官方 reference 逐位數相同);補不了才 fail-closed 不硬收 |
| 一次性 docker 跑 `ab.py verify`:全部 0 秒 FAIL、沒有 run dir(看起來像題目全壞) | 容器內 stage python 動態連 `libpython3.12.so`,`verify.sh` 有設 `LD_LIBRARY_PATH="$STAGE_ROOT/lib"` 而臨時指令沒有 → `python3` 本身載不起來;錯誤被 `> log 2>&1 && … || …` 吞成「FAIL」 | 臨時容器指令照抄 verify.sh 的 env(`PATH` + `LD_LIBRARY_PATH`);**0 秒失敗一律先開 log**,不要當成量測結果去歸因 |
| ADB 官方解在 Linux 全量自檢被判 `INVALID_NETLIST(1 項違規)`,電氣檢查其實全過;同一份 pack 在 darwin 的掃描結果卻是 PASS | **判定層 regression + 舊結果掩蓋**:(1) 為了抓「無行號」的 checker 違規,把違規 regex 放寬成 `^<交付路徑>:(?:\d+:)? ` → 官方面積檢查的 **OK 行**也以交付路徑開頭(`…circuit.spi: total on-chip device area OK …`)→ 被當成違規;checker 的通過行印的是**面積檢查轉換後的副本**路徑,「通過」偵測又錨在交付路徑 → 永遠偵測不到;(2) darwin 的 PASS 是 13:21 的結果,regex 在 13:30 才放寬 — **verifier 在掃描之後改過,先前結果就作廢**,只有全 50 題裡唯一帶面積檢查的這題被影響,抽樣閘全綠看不到 | 判定以官方 checker 的**通過行**為準(`^\S+: netlist check passed$`,任何路徑),不以交付路徑當錨;違規行只依 checker 文法辨識(`<檔>[:行]: <原因>: <文字>`);gate 無結構閘步驟(官方本來就沒有的題)不做此推論。判定層抽成 `verifiers/adb/judge.py`,合成 log 立 10 條斷言恆開(verify gate);**verifier / 判定層一改,兩平台全量自檢重跑**,不信抽樣 |
| 新 verify gate 報「官方結構閘反例竟通過」,但 verifier log 尾明明是 `INVALID_NETLIST` | gate 自己的接管壞:`"$(sed …run dir…)"log-ngspice-sky130.txt` — `run dir:` 行不含尾斜線,路徑與檔名接成 `…-f338log-ngspice-sky130.txt` → grep 對不到檔。該閘新加後只在單一指令層測過,全量 verify 由 Linux 先跑才現形 | 路徑與檔名一律顯式加 `/`(`"${rd:?}/log…"`);新 gate 加完**兩平台各跑一次全量 verify**才算數(單一指令層測試涵蓋不到 gate 的接管) |
| push 前掃描才發現:40 個 taskpack 的 `NOTICE.md` 含本機絕對路徑(`/Users/<帳號>/…/vendor/src/<name>-fixture`) | 產生器把 `$REPO` 展開後的快取絕對路徑插進產物文字 → 外洩本機帳號路徑,且換機器 / clone 到別處時 `--check` 全數 mismatch(冪等性只在本機成立) | 產物內一律寫 **repo 相對路徑**(`os.path.relpath(cache, <repo 根>)`);push 前 `git grep -n '/Users/' origin/main..HEAD` 掃一次;`--check` 換一個 cwd 再跑一次 |
| 補上 FFTW 後 builder 的符號檢查報「缺符號」、ngspice 檢查報沒連結 — 人工 `nm` 明明看得到 | **macOS 的 `nm` 符號帶前導底線**(`_fftw_execute`),`grep " T fftw_execute$"` 對不到;另一個錯查的是 `fftw_execute_dft_r2c` 這類**靜態連結後根本沒被保留**的符號(只留有被呼叫的) | 符號檢查 regex 寫成 ` T _?sym$`;查「有連結」要挑該元件**真的會呼叫**的入口符號(不是函式庫裡看起來相關的那個);nm 輸出先寫檔再 grep(鐵則 5)|
| ngspice 建置帶了 `--with-fftw3` 與 `CPPFLAGS/LDFLAGS`,全綠、`fft` 指令能跑 — 但頻譜數字仍是內建 FFT 的(1 V 正弦峰值 0.9223 而非 0.9996、10–100 MHz 洩漏 6.17e-4 而非 1.0e-4) | configure 的選配偵測「**偵測不到就靜默退回內建實作**」,不報錯;行為差 8% 卻沒有任何錯誤訊息 — 建置綠 ≠ 選配生效 | 選配驗「真的開了」三道:① builder 檢查組態結果(`config.h` 的 `#define HAVE_LIBFFTW3`)② builder 檢查 binary 符號(`nm` 對 `fftw_execute`)③ **verify gate 對拍已知數字**(「ngspice fft 走 FFTW」:峰值 0.99–1.01、洩漏 < 2e-4);①② 只證明「連了」,③ 才證明「用上了」|
| 寫 FFT 對拍 deck:ngspice 報 `linearize` 沒有可用向量、`meas sp` 對 `mag(v(in))` 量不到 | netlist 卡的 `.tran` 在 `.control` 區塊**之後**才執行,`linearize` 當下沒有向量;`meas` 的被測對象必須是 `let` 出來的向量,不能給運算式 | deck 寫成 `.control` 內:`tran` → `linearize v(in)` → `set specwindow=none` → `fft v(in)` → `let m = mag(v(in))` → `meas sp … MAX m FROM=… TO=…`;數值用 `echo VAR=$&name` 印出再由 python 判;閘內 ngspice 指令帶 `|| true`(判讀交給數值檢查,不讓 rc 蓋掉訊息)|
| `ONLY=ngspice tools/build.sh` 開頭橫幅印「選擇組件 59 個」,看起來 `ONLY=` 被忽略 → 誤判成在跑全量重建,殺掉進行中的建置 | 橫幅印的是 components.tsv 的**總數**(`run_list` 在 ONLY / START 的逐組件過濾之前就展開),主迴圈其實只跑一個;反過來 `ONLY=` 打錯名稱時靜默什麼都不做、rc 0 | 橫幅改印**實際會跑的組件數**(與主迴圈同語義的計數);選擇結果為空 → `die`(不再 rc 0 靜默);判斷「有沒有照選擇跑」看逐組件的 `(Ns)` 行,不看橫幅總數 |

## LLM 子代理派工(SL5 探針 2026-12-15/16;runner 端教訓,協定見 docs/agentbench-glm54-probe.md §5)

| 症狀 | 根因 | 修法 |
|---|---|---|
| 63 題派了 84 次、至少 10 題同檔被多個代理輪流覆寫、1 題在半定稿期被誤驗 | 平台「15 分鐘無進度」stall 報告被當成掛死 → 盲重派;但 GLM-5.4 長考的甦醒窗口是 **25–157 分**(思考 token 計在單次回覆內,看起來像掛死)— 原案根本沒死,重派案只是多了第二個寫入者,而所有嘗試共用同一個 `solution/` | **stall ≠ 死亡**:只在「死證」(代理終止通知帶錯誤)或牆鐘預算(45 分)到期且**零落檔**時才重派;每次嘗試寫**獨立目錄**(`a2/solution/`),以 `DONE` 標記收案而非完成訊息 — 結構上不可能互撞 |
| 帳本記 `FAIL/timeout`,其實是 `PASS`(gcd_0045;全量重驗才抓到) | 「最終落盤態重驗」做完 68 分鐘後,該題第 3 派才落盤覆寫成會過的版本 — 收案當下**還有活躍寫入者**,「沒有動靜」被誤當「全部終止」 | 收案前提 = 每個派工都有終止證據(完成通知 / 死證 / DONE),不是「一段時間沒動靜」;收案後再做一次**全量重驗對帳**(63 題只要 ~106 秒,零差對照是最便宜的保險);快照留存用 `cp -Rp`(`cp -R` 不留 mtime,事後查「定稿後晚寫」會全失真)|
| 大生成量題的代理**無聲死**:VGA ×3、ahuja ×2、encoder / gcd45 前二派全部零產出,死前不落任何檔 | 死因只有終止通知裡一行「response exceeded output token maximum」:大起點網表 / 大型時序 RTL × `thoughtLevel: max` × 任務書要求「單次回覆直接寫出完整交付」→ 推理 + 全檔內容超過單次回覆輸出上限 | 任務書改**先落盤再完美**(開工先把可編譯第一版寫進磁碟,再小修)+ 每次回覆只做一件事 + 大檔分段寫;「一次寫好」nudge 只救得了中量題。實證:同一題 VGA 三次零產出後,改「先求有骨架」任務書即首次落盤並通過功能測試(回饋重試 §8)|
| 報告寫「cid007-synth 面 0/3 = 最難題型」,實際上 synth 閘一次都沒跑到 | harness「第一個 FAIL 即停」(有效性先於分數)是正確設計;錯在解讀分層交叉表時把**抽樣層(題型)**當成**失敗面(哪個 verifier)**— 3 題都死在前置的 cocotb2 功能面 | 失敗歸因一律看「首個 FAIL verifier」;題型分層只用來講抽樣覆蓋,不能講能力面 |
| 27 個失敗裡 2 題功能模擬早已全過,只死在一行 lint 警告;另有一批只死在一行編譯錯 — 單發協定下卻全部計為能力不足 | 協定本身不給任何回饋(禁工具 + 單發)= 盲寫;**這是測量協定的限制,不是模型能力的量測結果** | 回饋通道落地(`ab.py feedback` + `run --rounds`,§4.6);分數檔必須標協定(單發 / outcome / assert),不同協定不可混比 |
| 回饋重試時 runner 在提示裡「解讀」回饋給錯方向:把回饋行裡的 `10000` 說成「4-bit 全 1 = 16」(其實是十進位一萬),代理照提示改,停在同一失敗面(simple_spi_0001) | runner(主代理)自己對回饋做換算與判讀;提示的權威性高於回饋行,代理被誤導 | runner 提示只**逐字引用** `feedback.md` 的行:不換算、不加診斷;真要給判斷,標明「runner 猜測,以回饋行為準」 |
| 等「代理完成通知」才收案 → 收案被拖慢;反過來太早收案又會被晚寫翻盤(上表 gcd_0045) | 代理落 `DONE` 後還會再跑一輪長考/總結回覆,通知比 `DONE` 晚 **0–17 分**(中位 ~4 分);「沒動靜」與「已終止」是兩件事 | 收案觸發 = `DONE` 落檔 → 快照(`cp -Rp`)→ 對快照 verify;45 分預算到期仍無 `DONE` = 快照收案並標「快照」;之後晚到 `DONE` / 90 分硬停 → 重收覆蓋;全部收完做全量重驗對帳 |
| 禁工具之下,回饋重試把「功能 1/2」改成「編譯不過」還落了 `DONE`(perf_counters_0001:`CNT_W'd1` 拿參數當 sized literal 位寬,iverilog 報 syntax error) | 代理看不到編譯結果,盲改後自認完成;編譯/lint 診斷要等**下一輪**回饋才拿得到 | 一輪回饋 ≠ 保證進步(退步要如實記帳);編譯/lint 診斷是下一輪最便宜的回饋 → 第二輪優先給;要即時診斷就得開放工具(待測變因) |
| 工具迴圈開了(selfcheck 上限 20 次/題),14 題仍是 0 過,自檢只用了 23 次;stall 回報每 15 分鐘一輪、看起來像排隊或掛死 | **瓶頸不在工具**:工具呼叫 129 次合計 14.6 秒;完成的模型請求 69% 時間在等第一個 token(`variant max` 每步思考 5–20 分,中位 957 s/請求),90 分內每個 agent 只走 4–9 步;另 5 個請求打滿 128k 輸出、0 工具呼叫(125 分鐘全損) | stall 回報照協定不動作;下一個變因 = 每步思考量(`variant`)與 / 或並發數,同題同工具只換這件;派工前後都用 usage DB 量 ttft 分位當體溫計 |
| runner 硬停(TaskStop)的 agent,完成通知只有一行「stopped」— 用量(token / 工具 / 時間)與死因都記不到,只能寫「無數」 | killed 的代理不產生用量通知;通知只是 display,不是帳 | 唯讀查 ZCode 本機 usage DB(`~/.zcode/cli/db/db.sqlite` 的 `model_usage` / `tool_usage`,`session_id LIKE 'sess_subagent_agent_<id>%'`):逐請求 token、ttft、`finish_reason`、工具秒數都在;`sqlite3 -readonly` 開,不改庫 |
| 只想測 `sc` 包裝範本改一行,重跑 `tl_prep.sh` 卻把 toolloop-1 十四題的 `a1/`(自檢 log、自備 TB、快照)全刪了 | `tl_prep.sh` 第一個動作就是 `rm -rf "$OUT/$t"` 重建工作目錄 — 它是「開新一輪」的腳本,不是冪等的產生器;上一輪的證據剛好放在同一個路徑 | 測範本只抽 heredoc 段在暫存目錄產 `sc`,絕不整支重跑;每輪證據放自己的目錄(`tl/`、`tl2/`…),收案後把 `a1/` 隨 `results_*/` 一起視為不可覆寫(2026-12-19 toolloop-2)|
| 同一份 `subagent-glm54-high` 定義,第一次派工的 usage DB 卻記 `variant=max`;不改變因就整輪照跑會量到舊組態 | agent 定義剛建 / 剛改,platform 的 profile 尚未熱載入,派工落到既有 profile | 每次派工後**先查 usage DB 的 `variant` 欄**(`session_id LIKE 'sess_subagent_agent_<id>%'`)再派其餘題;第一題當試派,variant 不對就停、清 `a1/`、不計(2026-12-19 toolloop-2 試派)|
| analog 題的 agent 回報:`sc spice` 不帶 deck 就炸(`deck[@]: unbound variable`)且不扣次數;`sc` 無參數回 `OK — 不適用` | runner 端 `sc` 包裝用 `set -u` + 空陣列展開(`deck=(); ... "${deck[@]}"`,bash 3.2 對空陣列展開報 unbound);`ab.py selfcheck` 對非 HDL 題的 compile 回 0 +「不適用」是設計,但任務書寫「最後跑一次 `sc` 編譯必須 OK」 | runner 端包裝(`_builds/probe/tl_prep.sh` 的 `sc` 範本)對空陣列用 `${deck[@]+"${deck[@]}"}`;harness 端 `ab.py selfcheck` 非 HDL 題的預設 kinds 改成公開 deck 的 spice、compile 標「不適用」,selftest 第 17 斷言鎖住(2026-12-19 toolloop-2)|

| toolloop-3 第一次開跑同時派 4 題,開派 1 分鐘內 4 個全部 `[1302][Rate limit reached for requests]`(usage DB `error_type=rate_limited`),連主 session 的請求也被限 | provider 對子代理同時連線有上限;toolloop-2 的「並發 ≤ 4」在當時沒撞上是運氣(離峰)| 子代理**並發上限 2**;派前查近 30 分鐘 rate_limited 計數必須為 0;被限流的實驗作廢、清 `a1/`、不計(2026-12-19)|
| 任務書寫「單次回覆寫檔 ≤ 150 行、不逐項展開推導」,前 4 題仍出 9 筆單回應 ≥ 5 萬 token、4 筆寫滿 128k(toolloop-3) | 提示側的「長度紀律」對生成階段沒有強制力 — 模型在生成中不會回頭看任務書;放寬預算(45 → 75 分)也沒帶來翻轉 | 生成側上限要由**平台 / runner 端**強制(單回應輸出上限、工具呼叫硬上限 = runner 包裝計數器),不要靠任務書;變因無效就中途記帳,不要為了「跑完」再燒數小時(2026-12-19 中止,樣本 6 題)|
| 要在 cocotb(iverilog)模擬落 VCD 卻開不出來:`bind` 直接 syntax error;加了 dump 模組也「VCD info: dumping is suppressed」 | iverilog 13 **不支援 `bind`**;cocotb runner 關 `waves` 時 vvp 命令列尾帶 `-none` = vvp 內建 dump 全停,**連使用者模組的 `$dumpfile/$dumpvars` 一起停**;runner 的 `waves=True` 走 FST(純 stdlib 解不了)且傾印全樹 | dump 模組當**第二個 root**(`build_args=["-s","ab_dump"]` + 來源檔;runner 的 `-s <top>` 只選一棵樹,多一個 `-s` 就多一棵)、路徑經 `+ab_trace=` plusarg 傳入(sweep 逐跑各自落檔);PATH 前置一個濾掉 `-none` 的 `vvp` 包裝(`exec` 真 vvp);`$dumpvars(1, <top>)` 只傾頂層 = 埠 + 頂層內部訊號(CVDP 實測 1–32 KB、wall 差 < 0.1 s;`cocotb2.sh`)|
| `die "…應含「$pat」"` 炸 `pat\xxx: unbound variable`(訊息亂碼、看不到是哪條) | bash 3.2 把緊接變數名的**多位元組字元**(`」`)吃進變數名 → 查無此變數;該 die 行平時不執行,只在斷言失敗時現形 = 最需要訊息的時候沒訊息 | 字串內變數後面緊接中文 / 全形標點一律寫 `${pat}`;既有 die 行遇到就順手改 |
| 改 selftest 的 heredoc 合成 log 後,一條既有斷言(交付檔編譯診斷行)無聲失效 | patch 的上下文行多帶一個前導空白 → 合成 log 的 `solution/x.sv:7: …` 變成有前導空白,行政策 `^(?:\S*/)?solution/` 不再匹配;heredoc 內**行首空白是資料的一部分** | 改 heredoc fixture 後 `git diff` 逐行看前導字元;合成 fixture 的關鍵行以 `grep -n '^solution/'` 之類錨住 |

## 教訓(流程面)

1. 新增組件前先 `grep -rn "python3\|pkg-config\|ZLIB\|Boost" <src>/CMakeLists.txt <src>/configure.ac` — 上游對系統標頭的隱性依賴幾乎都在這幾個關鍵字附近。
2. 凡是「macOS 過、Linux 掛」的標頭/連結錯誤,優先懷疑 **SDK 蒙混**(macOS SDK 自帶 zlib/tcl 等標頭),直接補 vendored 路徑,不要賭平台。
3. 兩平台的 regression baseline 分開記錄(`docs/regression-baseline-<os>-<arch>.md`),SKIP 要帶理由,FAIL 0 秒幾乎都是 harness bug 不是工具 bug。
