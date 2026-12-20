# SystemVerilog 前端決定紀錄(Ibex 可綜合之路)

> **狀態:已落地(2026-12-13,升級 A 段完成;A6 = Ibex 進 OpenROAD 亦落地,
> regression `e2e/orfs-ibex` × sky130hd)。**
> 兩平台斷網全綠:verify 77 項(read_slang gate 含)、regression 64/0/0(linux)、
> audit PASS。

> 2026-12-13 盤點(todo A1)。問題:yosys 0.44 與 iverilog v13_0 的內建 SV 前端不吃
> port/parameter 宣告裡的套件限定型別(`ibex_pkg::alu_op_e`,第一錯點 `ibex_alu.sv:10`),
> 只有 Verilator 吃得下 vendored Ibex → Ibex 沒有綜合路徑。

## 候選盤點

| 候選 | 結論 | 依據 |
|---|---|---|
| sv2v | **排除** | Haskell;官方預建檔無 Linux arm64;GHC 原始碼建置與離線自建契約衝突 |
| yosys-slang 外掛 | **不可行於現行 pin** | tag `2026-07-07` 支援 yosys **0.52–0.66**、`2026-11-24` 支援 **0.59–0.71**;**沒有任何現行 tag 支援 0.44**,且匹配 0.44 的歷史 tag 已自 repo 刪除(現存最早 tag = 2026-07-07)→ 外掛路線也得先升 yosys |
| **yosys 升級(採用)** | **內建 sv-elab** | 上游自 v0.67 起 sv-elab 整合進 yosys 本體(`frontends/slang`,`read_slang` 命令;CMake `YOSYS_WITHOUT_SLANG` 預設關 = 預設建)。v0.71(2026-11-12)綁 slang 核心 v12.1,compat suite 明列 Ibex |

## 決定

**升級 yosys v0.44 → v0.71,與 sby / eqy / mcy 同 tag 鎖步**(上游 tag 慣例自 0.45 起改
`yosys-0.44` → `v0.45`,四 repo 同步存在 v0.71)。內建前端優先於外掛:少一件組件、少一層
plugin ABI 綁定 — 與「單一 streamlined 工具鏈」的定位一致。實驗證據見下節。

## 實驗證據(2026-12-13,darwin arm64,Release + Ninja)

- 來源:git clone `v0.71` + submodules(共 164 MB;`frontends/slang/lib` = slang 合成引擎、
  `libs/slang` = slang 核心 v12.1、abc 隨 submodule)
- configure:`cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
  -DYOSYS_WITHOUT_READLINE=ON -DYOSYS_WITHOUT_TCL=ON -DYOSYS_USE_BUNDLED_LIBS=ON`
  (bison ≥3.6 require;_toolchain 的 3.8.2 可用)
- **read_slang × vendored Ibex**(`tests/ibex/ibex_core.f` 36 檔 + 補
  `prim_ram_1p_pkg.sv`;`--top ibex_core` + 4 個 `-I`):`synth -top ibex_core` 後
  **12,537 cells**(`$_AND_`/`$_MUX_`/`$_DFFE_*` 等 generic;CHECK 0 problems),
  **全程 3 秒**。唯二注意:①filelist 須補 `prim_ram_1p_pkg.sv`(Verilator 因 TB 不
  例化 prim_generic_ram_1p 而放行,slang 對所有輸入檔嚴查 package);②零 patch —
  套件限定型別、interface、`ibex_pkg::` 參數全數吃下
- **搬遷性**:`DESTDIR=… cmake --install build --prefix /` 佈出的樹,`bin/yosys` 自
  stage 位置執行 `-V`、`synth_ice40`(含 abc9)皆正常 — share 目錄與 0.44 同樣相對
  執行檔解析,既有 stage 樹契約不變

## A6:ORFS slang 前端接線(2026-12-13)

ORFS 26Q4 的 synth 前端是變數:`SYNTH_HDL_FRONTEND=slang` 時 `synth_preamble.tcl`
走 `read_slang -D SYNTHESIS --keep-hierarchy --compat=vcs --ignore-assertions
--top <DESIGN_NAME> -I… <檔案群>`(sv2v 在 26Q4 已不是 ibex 的路徑)。v0.71 內建
sv-elab 的旗標面與上游 yosys-slang 同源,ORFS 的旗標組合原樣可用,**ORFS 樹零 patch**。
接線:設計設定在 `tests/orfs/ibex/`(config/SDC/fastroute;RTL = vendored Ibex
v2.1.0 經 `tests/ibex/ibex_core.f` 清單,builder/orfs.sh 建置期 materialize 進
stage 的 `designs/{src,sky130hd}/ibex/`),regression `e2e/orfs-ibex`(-drc)逐平台
追蹤 — 詳 tests/orfs/README.md。

## v0.71 建置介面變化(builder/yosys.sh 改寫依據)

| 0.44(Makefile) | v0.71(CMake;GNUmakefile 已刪) |
|---|---|
| `make config-clang/config-gcc` | CMake 探測;C++20(GCC ≥11 / clang ≥17) |
| `ENABLE_PLUGINS=1` | `BUILD_SHARED_LIBS=ON`(預設)+ `plugin` 命令仍在 |
| `ENABLE_TCL=1`(vendored tcl) | `YOSYS_WITHOUT_TCL=OFF` + pkg-config 指 vendored `.pc` |
| `ENABLE_READLINE=0`(linux) | `YOSYS_WITHOUT_READLINE=ON` |
| zlib/libffi/readline CXXFLAGS/LINKFLAGS | `find_package` 族 + `ZLIB_ROOT` / `PKG_CONFIG_PATH` |
| `abc/.gitcommit` 佔位符過 check-git-abc | **同慣例保留**(`cmake/YosysAbcSubmodule.cmake` 讀 `abc/.gitcommit`;非 git 樹寫佔位符 → tarball 模式) |
| `PREFIX=/ DESTDIR=…` 安裝 | `CMAKE_INSTALL_PREFIX=/` + `DESTDIR=…` 等價;布局 share/yosys + lib/yosys(GNUInstallDirs) |

- eqy 的 `yosys-config --build` 旗標格式需對 CMake 產生的 config script 重驗(builder/eqy.sh)。
- smtbmc 的 bitwuzla patch(pitfalls §smtbmc):對 v0.71 的 `smtio.py` 重驗 pattern。
- 安裝後 `yosys-config` 仍產出(v0.71 有此 script),eqy/sby 依賴不受影響。

## 風險與對策

- 綜合結果 cell 數漂移(SERV / asap7 / mac16):升級後兩平台全量 verify + regression 對照
  baseline;`hilomap` 契約(DRT-0305)不變。
- **`write_smt2` 拒收 `$check`**(assert/assume):v0.71 要求 `prep` 後補 `async2sync`
  (sby 前端自帶前置,不受影響;verify.sh 的 smtbmc gate 已改)— pitfalls「上游怪癖」。
- `sby` v0.71 的 `sbysrc/sby_status.py` 硬性 `import click`(stage python 已有,mcy 依賴
  同源);上游 tests 新增的 `regression/jobserver_timeout` 硬性依賴 GNU `timeout` —
  darwin 裸機沒有 → vendor slim 掉(兩平台 suite 集合一致)。
- `read_rtlil`(amaranth)/`read_verilog`(migen)介面:RTLIL 格式向前相容,驗證照跑。
- 回退:vendor pin revert 即回 0.44(builder 重寫以另一 builder 檔並存,不覆蓋舊法)。

## 文件同步點(升級完成時)

- MVP.md yosys/sby/eqy/mcy 四列的 tag、offline-rebuild.md yosys 建置法、pitfalls.md 兩列
  (smtbmc bitwuzla、`abc -liberty` 逗號串 — v0.71 是否已拆)、agent-benchmarks.md §3.3、
  builder/eqy.sh 版本字串、README 現況表。

## 2026-12-20 補記:獨立 slang v11.0 進 repo(benchmark 評分前端,不是綜合前端)

- **動機不是綜合**:綜合前端仍只認 yosys 內建 `read_slang`(v0.71 內建 slang 核心 v12.1,零 patch)。
  獨立 slang 是為 **agent benchmark 的評分路線**:RTL-BenchLS 的 module 級等價檢查走
  「Yosys/Slang」,部分評分器精確要求 `pyslang==11.0.0`;另提供完整 driver(lint /
  elaboration / `--ast-json`)與 pyslang API。
- **pin v11.0 而非最新 v12.2**:同源同時產出 `slang` CLI 與 `pyslang 11.0.0`(與 yosys 內嵌的
  v12.1 核心**版本並存**;兩者互不相依 — 這是暫時的鑑別用途,收完 RTL-BenchLS 後評估是否
  收斂到單一版本)。
- **第三方依賴全離線、零 patch**:上游以 FetchContent 抓 fmt 12.1.0 / pybind11 v3.0.4 /
  mimalloc / cpptrace / Catch2 → 前兩者 vendor 進 `vendor/src/`,builder 以 CMake 標準覆寫
  `FETCHCONTENT_SOURCE_DIR_{FMT,PYBIND11}` 指向;後三者以選項關閉。
- **不安裝上游的 `pylib` 組件**:它的安裝步驟在缺 `pybind11-stubgen` 時會 `pip install`
  (觸網),且佈局是給 wheel 打包用的;type stubs(`.pyi`)不在離線契約內 → 模組由 builder
  手動排進 `site-packages/pyslang/`。
- **sv2v 維持排除**(理由不變:Haskell / 無 Linux arm64 預建檔 / GHC 與離線自建契約衝突)。
  RTL-BenchLS 只有 TinyGPU 的兩個 formal point 需要 sv2v → 這些題不收。
- 建置 271 秒(darwin arm64、Release);verify gate ×3(`--version`、SV → `--ast-json`、
  `pyslang` import)。**Linux 未驗**(收集期;兩平台全量驗證時補)。
