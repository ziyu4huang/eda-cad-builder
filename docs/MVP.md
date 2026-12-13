# MVP 定義(Offline OSS CAD Suite Reproduction)

> 目標:重現 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 的核心價值 —
> 一套「綜合 → 布局繞線 → 模擬 → 形式驗證 → 燒錄」的數位邏輯開源工具鏈,
> 但**全部原始碼就地化(vendored)進本 repo,可在離線的 Linux/macOS 機器上重建**。放棄 Windows。

Phase 1(2026-12 完成):ICE40 端到端 + ASIC STA/PnR 鏈,離線 macOS/Linux 全綠。
Phase 2(本次):**Python 工具鏈全面啟用 + ECP5 + 形式驗證(SMT)鏈**,
關鍵設計決策 — **套件內嵌自建 CPython runtime**(見「Python runtime 政策」),離線機不再需要 python3。

## Phase 1 範圍(已完成,全離線建置)

以完整「ICE40 FPGA 端到端流程」為驗收線,Phase 1 後段加入 ASIC/PnR 鏈(OpenSTA + OpenROAD):

```
Verilog → iverilog / verilator (模擬)
        → yosys synth_ice40 (綜合, 內含 ABC)
        → nextpnr-ice40 (布局繞線, 內含 chipdb)
        → icepack → 位元流 (燒錄: openFPGALoader)

Verilog → yosys (綜合) → OpenSTA (時序分析, sta binary)
        → OpenROAD (floorplan/CTS/route,內嵌同一份 libOpenSTA.a)
```

| 組件 | 角色 | 來源 pin |
|---|---|---|
| yosys + ABC | RTL 綜合(核心;內建 sv-elab `read_slang`)| git tag `v0.71`(abc submodule 隨之;abc/.gitcommit 須為 hex gitlink)|
| nextpnr (ice40) | 布局繞線 | `main` HEAD(見 MANIFEST;pin 0.11.1 吃不到 icestorm 新 chipdb 欄位) |
| icestorm | ICE40 chipdb 資料 + icepack/iceprog | `main` HEAD(見 MANIFEST) |
| iverilog | Verilog 事件驅動模擬器 | git tag `v13_0` |
| verilator | Verilog→C++ 循環合併模擬器 | git tag `v5.054` |
| openFPGALoader | FPGA 燒錄 | git tag `v1.2.0` |
| OpenSTA | 靜態時序分析(STA 引擎,單一建置雙消費) | git pin `e983e15b` (= OpenROAD 26Q4 src/sta 子模組) |
| OpenROAD | PnR:佈局/時脈樹/繞線/時序簽核 | git tag `26Q4`(CMake 建置;syn/slang 綜合前端移除) |
| zlib | 壓縮(靜態連結) | `v1.3.2` |
| readline | yosys 互動 shell(靜態連結) | `8.3` |
| boost | nextpnr / openFPGALoader / OpenROAD 依賴(靜態) | `boost-1.92.0`(slim) |
| eigen | nextpnr / OpenSTA / or-tools 依賴(header-only) | `3.4.0` |
| tcl / pcre2 / swig / spdlog / lemon | OpenSTA + OpenROAD 建置依賴(靜態/建置期) | `8.6.15` / `10.45` / `4.3.0` / `1.15.0` / `1.3.1` |
| cudd | OpenSTA BDD 引擎 | The-OpenROAD-Project/cudd `3.0.0` |
| abseil / protobuf / re2 / or-tools | OpenROAD gpl/mpl/par 的求解引擎鏈 | `20250512.0` / `v31.1` / `2024-07-02` / `v9.14` |
| libusb / libftdi | 燒錄器 USB 支援(靜態) | `1.0.30` / `1.5` |
| bison / flex / autoconf / automake / libtool | 建置期工具鏈(離線機自建) | `3.8.2` / `2.6.4` / `2.72` / `1.17` / `2.5.4` |

## Phase 2 範圍(本次 — Python 工具鏈 + ECP5 + 形式驗證)

### Python runtime 政策(Phase 2 核心決策)

上游 oss-cad-suite 內嵌 python3;本 repo Phase 2 起採同一政策但更進一步:

- **CPython 3.12 從原始碼自建**,是建置序列中第一個組件;二進位 + lib/python3.12 全部進套件
  (static libpython 連進 `bin/python3`,prefix 由 argv0 推導 → 可搬遷,無 dylib 汙染)。
- **執行期**:所有 python 工具(sby/eqy/mcy/yosys-smtbmc/icebox 群/amaranth/migen)的
  shebang 維持 `#!/usr/bin/env python3`,`environment` 啟動腳本把套件 `bin/` 放 PATH 最前 →
  一律解析到套件內 python3。純 python 套件(amaranth 及其依賴)裝進
  `lib/python3.12/site-packages`(隨 prefix 自動重定位)。
- **建置期**:meson、pytrellis、chipdb/bba 生成腳本全部用**套件內 python3** 執行 —
  離線機完全不需要預裝 python(前置清單較 Phase 1 縮減)。
- 不嵌入 openssl(pip/ssl 無需求;離線環境無網路);ensurepip 關閉(套件樹由 builder 完整安裝)。

### Phase 2 新增組件

```
Verilog → yosys -p "write_smt2" (形式模型)
        → sby (SymbiYosys) → smtbmc engine → yices / z3 / boolector / bitwuzla
        → PROVE/BMC 反例或證明

yosys → eqy (等價檢查) / mcy (突變覆蓋)
yosys synth_ecp5 → nextpnr-ecp5 (Trellis chipdb) → ecppack → 位元流
amaranth / migen (python HDL) → ( elaboration ) → yosys
```

| 組件 | 角色 | 來源 pin |
|---|---|---|
| CPython | 套件內 python runtime(建置期+執行期) | `3.12.16`(python.org tarball) |
| libffi | yosys plugins(ENABLE_PLUGINS)+ CPython ctypes(靜態) | `v3.5.2` |
| yices | SMT solver(smtbmc 引擎) | tag `yices-2.8.0`(vendored GMP 靜態連結) |
| z3 | SMT solver(smtbmc 引擎) | tag `z3-5.5.0` |
| CaDiCaL | SAT solver(boolector/bitwuzla 後端) | tag `rel-2.1.2`(= bitwuzla 0.9.1 wrap pin) |
| btor2tools | Btor2 前後端庫 | tag `1.0.4` |
| boolector(+btormc) | SMT/Btor solver(smtbmc + sby btor 引擎) | tag `3.2.4` |
| bitwuzla | SMT solver(meson;symfpu+lemon+CaDiCaL+GMP) | tag `0.9.1`(symfpu pin `40bdec00`) |
| sby(SymbiYosys) | 形式驗證前端(bmc/induction/prove) | tag `v0.71`(與 yosys 同步;上游自 0.45 起 tag 慣例改 `v0.x`)|
| eqy | 等價檢查前端 | tag `v0.71`(與 yosys 同步)|
| mcy | 突變覆蓋前端 | tag `v0.71`(與 yosys 同步)|
| prjtrellis(+database) | ECP5 架構庫 + chipdb 資料 | `main` pin `2b85dc46`(database submodule 隨之) |
| nextpnr (ecp5) | ECP5 布局繞線(同一 nextpnr 樹第二 arch) | (與 ice40 同 source) |
| ecppack/ecpunpack/ecppll | ECP5 位元流/PLL 工具(prjtrellis) | (prjtrellis 一併安裝) |
| amaranth | python HDL(及 jschon/pyvcd/Jinja2/MarkupSafe 依賴) | PyPI `0.6.0` |
| migen | python HDL | `main` pin `e19524c` |
| GMP | yices/bitwuzla 大整數庫(靜態) | `6.3.0` |
| meson / ninja | bitwuzla 建置工具(建置期,由套件 python 執行) | `1.9.2` / `1.12.1` |

Phase 2 一併啟用的既有組件開關:

- **yosys ENABLE_TCL=1**(Phase 1 因離線機無 tcl.h 關閉;現連 vendored 靜態 tcl 8.6.15)— `tcl` 命令可用。
- **yosys ENABLE_PLUGINS=1**(vendored libffi)— `plugin -i` 載入機制可用。
- **icestorm icebox.py 工具群**(icebox_vlog/icebox_asc_to_hlc/hlc2asc/icebox_html…)+ chipdb txt 進套件 `share/icebox`。
- **yosys-smtbmc / yosys-witness**(Phase 1 已隨 yosys 安裝,Phase 2 起納入驗證與回歸)。

## Phase 3 範圍(OpenROAD P&R e2e + ngspice + cocotb/fusesoc)

Phase 3(2026-12-11)補四個缺口:**OpenROAD 從「建置驗證」升級為「流程驗證」、SPICE 模擬、
python 驗證框架、開源 PDK 評估**:

| 項目 | 內容 | 驗收 |
|---|---|---|
| OpenROAD P&R e2e | asap7 fixture(tests/pnr/:trimmed liberty 16 cells + tech/cell LEF,~600KB)→ yosys dfflibmap/abc 綜合 → OpenROAD floorplan→place→CTS→GRT→DRT 全流程 | DRT 零 violation + DEF instance>0 + STA slack MET |
| ngspice | SPICE 電路模擬(ngspice-47,console batch) | RC transient `.measure` = 1-exp(-5) 理論值 |
| cocotb | python testbench(cocotb 1.9.2,sdist 原地編譯;VPI 模組連 shared libpython)| python 驅動 iverilog DUT,計數斷言 PASS=1 FAIL=0 |
| fusesoc | 專案管理器(2.1,依賴 edalize 0.4.1 — 刻意不升 2.4 避免 pydantic 重依賴)| .core 解析 → edalize → iverilog sim PASS |
| PDK 評估 | docs/pdk-evaluation.md(volare sky130 ~330MB/1.5GB 實測等)| 文件;sky130 vendoring 列 stretch |

配套變更:**CPython 改 `--enable-shared`**(cocotb VPI 模組在 Linux 必需 shared
libpython;static 非 PIC 連不進 .so)。macOS relocation 依賴 make 後的
install_name_tool 改寫(@rpath)+ ad-hoc codesign;Linux 不走 rpath(`$ORIGIN`
過不了 CPython 遞迴展開的 LDFLAGS),由 run_component/environment 的
`LD_LIBRARY_PATH` 收斂(vvp 同契約)。詳見 docs/pitfalls.md「Phase 3」段與
docs/pdk-evaluation.md。

驗證狀態(2026-12-12):darwin arm64 verify 45/45 + regression 46 PASS/0 FAIL/2 SKIP;
Linux(ubuntu 24.04 arm64,斷網容器)verify 45/45 + regression 47 PASS/0 FAIL/1 SKIP —
兩平台 regression 重跑均與 Phase 2 基線一致(shared python 零波及)。
baseline 文件含速度/硬體基線(總耗時 + CPU × cores,`tools/regression.sh` 產生):
darwin 458s(Apple M5 Max × 18)、linux 容器 367s(OrbStack VM,型號以 host 為準);
數字僅供相對對照,FAIL/PASS 才是判準。

## Phase 4 範圍(真設計基線:SERV RV32E CPU)

Phase 4(2026-12-12)把驗證載體從玩具 counter 升級為**真實開源晶片設計**:
[SERV](https://github.com/olofk/serv)(olofk/serv 1.4.0,bit-serial RV32E,
~125 LUT / ~2.1kGE,世界最小 RISC-V、多次 tapeout 實績;作者即 FuseSoC 作者,
ISC 授權)。RTL 快照進 `tests/serv/rtl/`(17 檔 + LICENSE;vendor 快取由
`tools/vendor.sh` pin tag 取回,MANIFEST 記 SHA)。設計頂層:

- `serv_rf_top`:SERV + 內建暫存器檔,僅暴露 ibus/dbus/ext — sim/cocotb 用
- `serv_pnr_top`(自寫 wrapper):`RESET_STRATEGY="NONE"`(asap7 trimmed SEQ
  lib 只有純 DFF)、`WITH_CSR=0`、位址匯流排曝露 [31:2]([1:0] 結構上恆 0)—
  synth/STA/P&R/ECP5 用

測試程式(RV32I):`addi x1,5; addi x2,7; add x3,x1,x2; sw x3,0(x0); jal self`
— dbus 寫出 12 判 PASS;匯流排協議比照 servant_ram 零等待同步模型。

| gate | 頂層 | 工具鏈 | 驗收 |
|---|---|---|---|
| yosys generic synth | serv_pnr_top | yosys `synth -flatten` | netlist.json(~3.7k cells / 1163 DFFE) |
| fusesoc | tb_serv_smoke | fusesoc→edalize→icarus | 執行程式,dbus 寫出 12 |
| ECP5 | serv_pnr_top | synth_ecp5→nextpnr-ecp5→ecppack | 85k CABGA756 位元流 |
| asap7 綜合 | serv_pnr_top | dfflibmap+abc+**hilomap** | ~7k cells 全映射 trimmed lib |
| OpenSTA | serv_pnr_top | asap7 trimmed lib + SDC | 真 CPU FF→FF path report_checks |
| OpenROAD P&R | serv_pnr_top | floorplan→place→CTS→GRT→DRT | DRT 零 violation + DEF>0(~950um²/47%) |
| cocotb | serv_rf_top | python TB 直接驅動匯流排 | x3=12 @ cycle 141,PASS=1 |
| formal | serv_alu | SBY/smtbmc(yices)| bool 路徑 xor/or/and/zero 組合性質 PASS |

**hilomap 是 P&R 的必要步驟**:abc 會不確定產生常數 concat(位址 [1:0] 恆 0 等),
常數 net 被 OpenROAD reader 標成 GROUND、detailed_route 拒絕(DRT-0305);
hilomap 把常數映射成 TIEHI/TIELO cell(fixture 白名單已加)。詳見
docs/pitfalls.md「Phase 4」段與 tests/serv/README.md。

P&R 的 1ns slack VIOLATED 屬預期(最小化流程無 repair_timing、abc 只給
2-input 閘 → 深組合鏈);SERV P&R gate 判準 = 流程通 + DRT 零 violation +
產物,slack 記 QoR。ngspice 維持 block/cell 級(RC `.measure`),不對 CPU
做電晶體級。ORFS 官方設計(gcd/riscv32i)對照列 stretch。

## 明確放棄(MVP 外)

- **yosys/nextpnr 的 libpython 綁定**(pyosys、nextpnr BUILD_PYTHON):需內嵌 libpython
  動態庫與開發標頭,搬遞性成本高;python「語言層」整合以獨立 CLI 工具覆蓋(sby/eqy/mcy/amaranth)。
- **GUI**:gtkwave、surfer、nextpnr GUI(`-DBUILD_GUI=OFF`)。
- **cvc5 / pono / avy / suprove**:依賴鏈龐大(cvc5 需多項式庫叢集、pono 需 flex/bison+
  整套 solver 矩陣),sby 的 smtbmc/btor 引擎已由 yices/z3/boolector/bitwuzla 覆蓋。
- **apicula(Gowin)/ nexus / mistral / himbaechel**:晶片家族晶際庫管線,Phase 3 候選。
- **Windows**、交叉編譯、docker cross-image(上游機制,本 repo 改為 native build)。

## 離線機器前置需求(唯一的外部假設)

Phase 2 起進一步縮減:**C/C++ 編譯器(cc/c++)、GNU make、cmake、bash、tar、xz、perl(autoconf 需要)**。
python3 **不再是前置需求**(套件第一個組件就是自建 CPython,建置期與執行期都用它)。
除此之外一切(build 工具鏈 bison/flex/autoconf、python runtime、所有庫、所有 EDA 工具)都從本 repo 原始碼建出。

## 成功判準

1. `tools/build.sh` 在離線環境一次跑完,產出 `output/stage/`(`tools/pack.sh` 打包成可搬遷 tarball)。
2. `tools/verify.sh` 全綠:Phase 1/2 全項 + Phase 3 — 每個 solver `--version`、
   sby BMC/induction 煙囪、smtbmc+yices 煙囪、ECP5 端到端(synth_ecp5→nextpnr-ecp5→ecppack)、
   icebox_stat/explain/vlog + icepack↔iceunpack roundtrip、amaranth/migen elaboration、
   OpenROAD P&R 全流程(DRT 零 violation + slack MET)、ngspice RC `.measure`、
   cocotb python testbench、fusesoc core→iverilog sim。
   (icestorm main 的 icebox_asc2hlc/hlc2asc 對 PnR 產生的 asc 有上游缺陷 —
   IO tile 的 ieren 查表為 None,屬上游問題,列為已知限制。)
3. `tools/regression.sh` 跑各工具上游回歸測試,輸出 per-tool pass/fail 摘要表,
   存檔為平台化 baseline 文件 — 後續變更以此為對照基準:
   - `docs/regression-baseline-darwin-arm64.md`:46 PASS / 0 FAIL / 2 SKIP(2026-12-11)
   - `docs/regression-baseline-linux-arm64.md`:47 PASS / 0 FAIL / 1 SKIP(2026-12-11,
     ubuntu 24.04 arm64 斷網容器,前置僅 cc/c++/make/cmake/perl/bash/tar/xz)
   - SKIP 均為測試機工具限制(yosys/arch 需 bash≥4、yosys/memories 需 gawk),非建置問題。
4. 建置路徑零網路存取(稽核通過;`tools/audit-offline.sh`,88 個 vendored 來源)。
5. Linux VM(ubuntu 24.04,`tools/test-linux-docker.sh` 斷網;v2 前置縮減版,**無 python3**)
   全量建置 + 驗證通過。
