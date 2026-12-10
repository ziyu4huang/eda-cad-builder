# MVP 定義(Offline OSS CAD Suite Reproduction)

> 目標:重現 [yosyshq/oss-cad-suite-build](https://github.com/yosyshq/oss-cad-suite-build) 的核心價值 —
> 一套「綜合 → 布局繞線 → 模擬 → 燒錄」的數位邏輯開源工具鏈,
> 但**全部原始碼就地化(vendored)進本 repo,可在離線的 Linux/macOS 機器上重建**。放棄 Windows。

## MVP 範圍(Phase 1 — 必須全部可離線建置)

以完整「ICE40 FPGA 端到端流程」為驗收線,Phase 2 加入 ASIC/PnR 鏈(OpenSTA + OpenROAD):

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
| yosys + ABC | RTL 綜合(核心) | git tag `yosys-0.44`(abc submodule 隨之) |
| nextpnr (ice40) | 布局繞線 | git tag `nextpnr-0.11.1` |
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

## 明確放棄(MVP 外)

- **Python 系工具全數放棄**(使用者指定):sby、mcy、eqy、smtbmc、amaranth、migen、
  yosys 之 python 套件、icestorm 的 icebox.py 工具群、apicula 等。
- **GUI**:gtkwave、surfer、nextpnr GUI(`-DBUILD_GUI=OFF`)。
- **其他 FPGA 家族**:ECP5(prjtrellis)、nexus、gowin、gatemate — Phase 2 候選,
  其 bba 生成管線複雜(需 native build + 額外 chipdb)。
- **Formal / SMT 系**:z3、yices、boolector、bitwuzla、cvc5、pono、avy、suprove —
  其消費端(sby/smtbmc)是 python 工具,一起放棄才有意義。
- **Windows**、交叉編譯、docker cross-image(上游機制,本 repo 改為 native build)。
- 套件內 python runtime(上游內嵌 python3 — 本 MVP 不需要)。

## 離線機器前置需求(唯一的外部假設)

工具鏈二進位:**C/C++ 編譯器(cc/c++)、GNU make、cmake、bash、tar、xz、python3(僅建置腳本用)、perl(autoconf 需要)**。
除此之外一切(build 工具鏈 bison/flex/autoconf、所有庫、所有 EDA 工具)都從本 repo 原始碼建出。

## 成功判準

1. `tools/build.sh` 在離線環境一次跑完,產出 `output/oss-eda-suite-<os>-<arch>/`。
2. `tools/pack.sh` 產出可搬遷 tarball(抽到任意路徑即可用,`environment` 啟動腳本)。
3. `tools/verify.sh` 全綠:每個工具 `--version`;yosys→nextpnr→icepack ICE40 端到端;
   OpenSTA `report_checks` 端到端(read_liberty→read_verilog→link);openroad Tcl 啟動;
   iverilog/vvp 模擬;verilator lint+sim;openFPGALoader `--help`。
4. 建置路徑零網路存取(稽核通過)。
5. Linux VM(ubuntu 24.04,`tools/test-linux-docker.sh` 斷網)全量建置 + 驗證通過。
