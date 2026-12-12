# External Repos:PDK 與 Cross Toolchain

> 原則:**core repo 只放「可從原始碼離線重建」的工具本體**;資料(PDK)與裝起來
> 超過 ~100 MB 的重型產物切到 sibling repo,同一命名家族 `eda-cad-builder-*`。
> core 以 commit pin 引用,offline builder 只讀本地 mirror。

## 1. 切分規則

| 類別 | 判準 | 去處 |
|---|---|---|
| 工具原始碼 | vendor 來源 ≤ ~100 MB、兩平台可從源重建 | core(`vendor/src`)|
| 二進位例外 | 原始碼建置成本遠超價值且各平台有官方 wheel(KLayout:源 371 MB)| core 記 URL + sha256,wheel 隨套件 |
| **PDK 資料** | 純資料、無編譯、單一 PDK 數百 MB | external `eda-cad-builder-pdk-<name>` |
| **重型工具** | 來源或安裝產物 > 100 MB(GCC cross) | external `eda-cad-builder-toolchain-<target>` |

> 100 MB 門檻的來由:core 減肥後整棵樹快照 302 MiB,單一組件吃掉三分之一以上就
> 破壞 partial clone 的意義;且 PDK/toolchain 的更新節奏與 EDA 工具脫鉤。

## 2. 共用介面契約

```
core:
  vendor/EXTERNAL.txt          # <name>  <url>  <commit>   (pin;單一真相)
  vendor/external/<name>/      # 本地 mirror(gitignored;網路機拉、離線機用 tar 搬)
  tools/fetch-external.sh      # (網路機)依 EXTERNAL.txt 取得 / 更新 mirror、寫回 pin
  builder/<consumer>.sh        # 從 vendor/external/<name> 取用,不觸網
external repo:
  VERSION                      # 上游版本(如 volare / sky130 release tag)
  MANIFEST.sha256              # 全檔 checksum(離線機驗完整性)
  <資料本體,單層扁平、每檔 < 100 MB — GitHub 單檔上限>
```

- `tools/audit-offline.sh` 對已 pin 但 mirror 缺失的 external 記 SKIP(帶理由),
  消費該 external 的元件即不在建置閉包;mirror 存在時驗 sha256。
- external repo **只留單一快照歷史**(每次上游更新 = squash 一個 commit),避免重演
  core 減肥前的歷史膨脹;需要舊版時 pin 舊 commit 的 bundle,而非留整條歷史。
- sparse/partial clone 對 external 同樣適用:資料按 library 分目錄,只取需要的。

## 3. `eda-cad-builder-pdk-sky130`

### 3.1 為何獨立成 repo(而不是塞 core)

- 體積:volare 預建子集 hd 約 330 MB(壓縮)/ 1–1.5 GB(解壓);進 core 會讓樹快照
  從 302 MiB 翻倍以上,且 100% 是不參與編譯的資料。
- 授權隔離:PDK 是 Apache-2.0 的獨立授權主體,獨立 repo 變更履歷乾淨。
- 多消費者:ORFS platform、Magic tech、KLayout layer properties、ngspice models
  都吃同一份;另有 gf180mcu、IHP SG13G2、Nangate45 排隊 — 同一個模子複製。
- 更新節奏不同:PDK 幾個月一版,工具幾週一版;分開 pin 才不會互相綁架。

### 3.2 內容規劃

```
eda-cad-builder-pdk-sky130/
  VERSION                 # 例:sky130-20250729(volare release tag)
  MANIFEST.sha256
  sky130_fd_sc_hd/        # 標準單元主力庫:LEF / lib(全 corner)/ GDS / SPICE / verilog
  sky130_fd_sc_hvl/       # 高壓單元
  sky130_fd_pr/           # 基礎原件(PNP/MOS/電容…,Magic tech)
  sky130_fd_io/           # PAD / IO
  sky130_fd_sram/         # SRAM macro(sky130_sram_2kbyte_1rw1r_32x8_8)
  sky130_generic/         # tech 匯縯、magicrc、layers、spice models(ngspice 用)
```

- 來源:volare(`chipfoundry/volare`)預建 tarball;或 `open_pdks` 的
  `sky130A`/`sky130B` 安裝產物。**不自建 open_pdks**(40–50 GB 建置暫存)。
- core 的消費者:`builder/pdk-sky130.sh`(資料性 component,只做驗 checksum +
  佈進 `share/pdk/sky130`);ORFS platform 目錄以 symlink/複製指向同一份。

## 4. `eda-cad-builder-toolchain-riscv`

### 4.1 體積實測(2026-12-13)

| 元件 | 來源壓縮檔 | 備註 |
|---|---|---|
| GCC 14.2.0 | **92.3 MB**(`.tar.xz`;`.tar.gz` 160.7 MB)| 單此就接近門檻 |
| binutils ~25 MB、GDB ~25 MB、OpenOCD ~15 MB、picolibc/newlib ~20 MB、MPC ~2 MB | 合計 ~90 MB | |
| **來源合計** | **~180 MB** | 已超 100 MB 門檻 |
| 安裝產物(riscv32 / riscv64 multilib) | 數百 MB – 1 GB+ | |

→ **判定:external**。

### 4.2 需求拆解

用途分三層,大小與必要性不同:

| 層 | 內容 | 服務的設計 | 體積 |
|---|---|---|---|
| **T1 裸機編譯(必要)** | `riscv32-unknown-elf` GCC + **picolibc** + binutils | SERV(RV32E)、Ibex(RV32IMC)、PicoRV32 | 最小;gcc 關掉 C++/fortran/ada 等前端後 ~200–300 MB |
| T2 除錯 | OpenOCD(JTAG)+ GDB | 矽前 FPGA 原型 / 矽後 | ~60 MB |
| T3 系統級 | `riscv64-unknown-linux-gnu` + glibc + QEMU(ISS)| 跑 Linux 的核(CVA6、Ariane)| >1 GB — 另案 |

### 4.3 建置配置(T1 + T2,在 external repo 內離線可重建)

- GCC 配置:`--with-arch=rv32imc --with-abi=ilp32 --with-multilib-generator`
  (同時覆蓋 RV32E 的 `-march=rv32e`,SERV 用);停用不需要的前端
  (ada/fortran/go/objc/objc++/m2/d);**保留** libstdc++(benchmark 參考程式常用 C++)。
- C 函式庫:**picolibc**(輕、bare-metal 友善)為主;newlib 為備(部分參考程式假設 newlib)。
- 依賴:GMP / MPFR / **MPC**(MPC 需新 vendor;core 已有 gmp、mpfr 可共用來源)。
- 與 core 的關係:toolchain repo 自帶精簡的建置腳本,沿用 core 的
  `builder/common.sh` 慣例(prepare_src / run_component / 離線契約),但不依賴
  core 的建置產物 — 兩個 repo 可各自獨立重建;唯一共用的是 gmp/mpfr 來源 pin。

### 4.4 core 端怎麼用

- `verify.sh` 加 gate(`riscv32-unknown-elf-gcc --version`、編一個 hello/SERV 的
  軟體 hex 並在 iverilog 上跑 SERV),external mirror 缺失時 SKIP 帶理由。
- 這一條接上後,SERV/Ibex 基線從「RTL 驗證」升級為「軟體 → 指令記憶體 → 模擬」,
  也就是 agent 評測裡「改 RTL 後跑真程式」的迴圈([agent-benchmarks.md](agent-benchmarks.md))。

## 5. ARM

不建 cross toolchain repo:`arm-none-eabi-gcc` 同樣 >100 MB,但沒有開源 ARM RTL
可當被測設計(IP 需授權、標準庫綁 foundry NDA)。本 suite 對 ARM 的角色是
「授權 IP + 商用 PDK 之外,離線可建的驗證/整合位」(模擬、形式、FPGA 原型),
有實際需求時再比照 RISC-V 模子開 `eda-cad-builder-toolchain-arm`。
