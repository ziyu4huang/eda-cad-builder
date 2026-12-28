# External Repos:PDK 與 Cross Toolchain

> 原則:**core repo 只放「可從原始碼離線重建」的工具本體**;資料(PDK)與裝起來
> 超過 ~100 MB 的重型產物切到 sibling repo,同一命名家族 `eda-cad-builder-*`。
> core 以 commit pin 引用,offline builder 只讀本地 mirror。

## 0. 現況(2026-12-27:external = git submodule,相對 URL;`sky130` 已更名 `pdk-sky130`)

> **轉型決策(2026-12-20)**:external repo 從「`EXTERNAL.txt` pin + gitignored mirror」轉為
> **實體 git submodule**(路徑 `vendor/external/<name>`),以支援 core repo 的模組化拆分路線。
> 三個 external 皆已轉 ✅(`pdk-sky130`、`klayout`、`cvdp-heavy`)。**過渡契約**:
>
> - 機制真相 = `.gitmodules`(**相對 URL** `../<repo>`)+ gitlink(commit);`vendor/EXTERNAL.txt`
>   保留為文件性 pin 記錄,兩者必須一致 — `tools/submodule-lint.sh`(audit 呼叫)驗:
>   相對 URL、命名/路徑、index gitlink == `EXTERNAL.txt` commit、反向不漏列。
> - 離線機:`git submodule update --init vendor/external/<name>`(或 bundle/tar 搬入後
>   checkout 對齊 pin);`tools/fetch-external.sh` 雙模式(submodule / 舊 mirror)。
> - 未來新增 external 直接開 submodule,命名 = `eda-cad-builder-<kind>-<name>`、
>   路徑 = `vendor/external/<kind>-<name>`(見 §0b 規則 2)。
> - 已知取捨:`tools/make_klayout_cli.sh` 的產物落在 submodule 內(未 push 的
>   `cli/` 本地工作 = dirty submodule;push 後由 pin 收編)。

| repo | 內容 | 體積 | submodule 路徑 → pin(gitlink = `EXTERNAL.txt`)|
|---|---|---|---|
| [eda-cad-builder-pdk-sky130](https://github.com/ziyu4huang/eda-cad-builder-pdk-sky130) | sky130 HD 家族(volare `sky130-c6d73a35`,2025-08-09):common、fd_pr、fd_pr_reram、fd_io、fd_sc_hd、fd_sc_hvl、sram_macros、ml_xx_hd + **ORFS sky130hd platform**(`tarballs/orfs-platform-sky130hd.tar.gz`,26Q4;upstream 的懸空 symlink `rcx_patterns.rules→sky130hs` 以實體檔取代)。另有 `rusteda-e7a6777d/`(只給 rust core)| 391 MB(11 個分片)| `vendor/external/pdk-sky130` → `2d032c6d80ad` |
| [eda-cad-builder-klayout](https://github.com/ziyu4huang/eda-cad-builder-klayout) | KLayout 0.30.14 cp312 wheel × 4 平台 + `install.sh` | 91 MB | `vendor/external/klayout` → `8a26432f30da` |
| [eda-cad-builder-pdk-ihp](https://github.com/ziyu4huang/eda-cad-builder-pdk-ihp) | IHP SG13G2 11 檔 fixture(`pdk/`,open PDK `cc9afba5`)+ first-chip sample(`samples/first-chip/`);manifest = `pdk.sha256`(路徑相對於 `pdk/` → `EXTERNAL.txt` 寫 `pdk:pdk.sha256`);與 rust 共用 | 小 | `vendor/external/pdk-ihp` → `d16ebbd81bc8` |
| [eda-cad-builder-bench-cvdp-heavy](https://github.com/ziyu4huang/eda-cad-builder-bench-cvdp-heavy) | CVDP v1.1.0 heavy 分集的 context git bundle × 35(上游目錄名 / 檔名原樣;只有 `tools/make_cvdp_agentic_taskpack.sh` 重生 / `--check` 時讀,跑題不需要)。learn_fpga(114 MB)超 GitHub 單檔上限 → 切 `.part-00/01`(**不用 LFS**:LFS 客戶端要另裝、物件要連網,破壞離線搬入)| 297 MB | `vendor/external/bench-cvdp-heavy` → `655da941db91` |

> 上表的 pin 只是**文件**;單一真相 = `git submodule status` 與 `vendor/EXTERNAL.txt`。
> pdk-ihp 於 2026-12-27(Step 5a)加入。2026-12-27 的三個 bump 都只動 README / LICENSE(資料逐檔 sha256 不變;GitHub compare 驗過),
> 對應 [repo-family-plan.md](repo-family-plan.md) Step 2。

core 端介面已落地:`.gitmodules` + gitlink(submodule)、`vendor/EXTERNAL.txt`(文件性 pin)
+ `tools/fetch-external.sh`(雙模式)+ `tools/submodule-lint.sh`(契約閘)。**消費端已接線
(Phase 7,2026-12-13)**:`builder/pdk-sky130.sh`(volare → `share/pdk/sky130` + platform →
`share/orfs/flow/platforms/`)、`builder/klayout.sh`(wheel → site-packages + `bin/klayout` shim)、
`builder/orfs.sh`(ORFS flow 子集 → `share/orfs`)。submodule 缺失/未初始化時 builder **die 帶
補救指引**;audit-offline.sh 對 pins 獨立檢查(submodule 在 = 驗 commit 對齊 + manifest,缺 =
SKIP 帶理由)。

## 0b. 與 `eda-cad-builder-rust` 共用的 external repo 規則(normative)

**決策(2026-12-27)**:PDK 資料住在 sibling repo、以 git submodule 被兩個 core 消費 —
本 repo 與 [eda-cad-builder-rust](https://github.com/ziyu4huang/eda-cad-builder-rust)。
**本節是規範(normative)**;rust 的 `docs/offline.md` §1b 是 rust 端的摘要,以本節為準。
各 shared repo 的即時 pin 表在該 repo 的 README「Consumers」表(不在此複製)。

| shared repo | submodule 路徑(兩個 core 相同)| 本 repo 讀 | rust 讀 | 本 repo 的閘 |
|---|---|---|---|---|
| `eda-cad-builder-pdk-sky130` | `vendor/external/pdk-sky130` | `tarballs/`(volare `c6d73a35` + ORFS sky130hd)| `rusteda-e7a6777d/`(Ciel/open_pdks `e7a6777d`)| `builder/pdk-sky130.sh` manifest 驗證 + ORFS e2e 閘 |
| `eda-cad-builder-pdk-ihp` | `vendor/external/pdk-ihp` | repo root — **完整性閘 only**(`tools/ihp-integrity.sh`:pdk.sha256 11/11 + expected.json files;本 repo 尚無 IHP 消費者)| repo root(`pdk/`、`samples/first-chip/`)| verify「pdk-ihp 完整性」2 閘(正控 + 負控 5)、audit pins |
規則:

1. **一個 PDK 一個 repo — 不為消費者 fork PDK repo。** 同一 PDK 的不同上游建置並存為該 repo 的
   頂層子目錄(sky130:`tarballs/` = 給本 repo、`rusteda-e7a6777d/` = 給 rust;兩者 LEF hash
   不同,**不可互換**)。
2. **Submodule URL 一律相對**(`.gitmodules` 的 `url = ../eda-cad-builder-<name>`),整個
   `eda-cad-builder-*` 家族從同一個 clone(GitHub 或本機 mirror)都解析得出,搬 org 也不必改。
   **路徑 = `vendor/external/<name>`,其中 `<name>` = repo 名去掉 `eda-cad-builder-` 前綴**(兩者必須相同;
   `tools/submodule-lint.sh` S2 把關)。新 repo 命名建議 `eda-cad-builder-<kind>-<name>`
   (`pdk-` / `bench-` / `toolchain-`);既有的 `eda-cad-builder-klayout` 沒有 kind 前綴,是規則允許的舊名,
   不是例外。*(2026-12-28 定稿:原「<kind>-<name>」寫法對 klayout 不成立、又讓 `cvdp-heavy` 成為列名例外;
   改為「路徑 = repo 名去前綴」後 `cvdp-heavy` 已更名 `bench-cvdp-heavy`,例外表清空。)*
3. **兩個 core 必須 pin 到「消費資料內容相同」的 commit** — 對每個被消費路徑,sha256 逐一相同。
   兩個 pin 之間**只有 README / LICENSE 的差異是允許的**,記錄在該 repo README 的 consumers 表;
   資料變動仍使每個消費者一起前進。*(2026-12-27 放寬;原規則「同一 commit」會讓 PDK repo
   每改一次 README 就強制兩個 core 各 re-pin 一次。)*
4. **絕不從 `vendor/external/<name>/` 內 commit** — detached HEAD,且 submodule 的 remote 可能指向
   本機 sibling。改 sibling repo、從那裡 push、再 bump **每個**消費者的 gitlink 並跑各自的
   audit + verify。
5. **離線機:** 每個 sibling 以 `git bundle` / tar 搬入,再 `git submodule update --init
   vendor/external/<name>`(superproject 的 origin 是本機路徑時加 `-c protocol.file.allow=always`)。
   submodule 未初始化 = builder die 帶補救指引、verify 閘不會退化成一排 MISSING。
6. GitHub 對任一 core 的 *Download ZIP* **不含** submodule 內容(資料數百 MB,by design);
   要 `git clone --recurse-submodules`。

執行面:本 repo 的 audit 檢自己的 gitlink == checkout、`EXTERNAL.txt` 一致、以及被消費內容的
hash(`MANIFEST.sha256` / `pdk.sha256`);rust 端為 audit A6 + verify G6/G7。
**跨 core 的 pin 相等不 audit** — 它是規則 3「內容相同」的文件性結果。


## 1. 切分規則

| 類別 | 判準 | 去處 |
|---|---|---|
| 工具原始碼 | vendor 來源 ≤ ~100 MB、兩平台可從源重建 | core(`vendor/src`)|
| **PDK 資料** | 純資料、無編譯、單一 PDK 數百 MB;**含 ORFS 的 platform 目錄**(見 §5)| external `eda-cad-builder-pdk-<name>` |
| **重型工具** | 來源或安裝產物 > 100 MB(GCC cross),或以預建二進位取得(KLayout:源 371 MB) | external `eda-cad-builder-<kind>-<name>` |

> 100 MB 門檻的來由:core 減肥後整棵樹快照 302 MiB,單一組件吃掉三分之一以上就
> 破壞 partial clone 的意義;且 PDK/toolchain 的更新節奏與 EDA 工具脫鉤。

## 2. 共用介面契約

```
core:
  .gitmodules                  # 路徑 + **相對** URL ../<repo>(submodule 機制真相;tools/submodule-lint.sh 把關)
  vendor/external/<name>/      # submodule checkout(gitlink = pin;離線機 submodule update --init 或 bundle/tar 搬入)
  vendor/EXTERNAL.txt          # 文件性 pin 記錄(與 index gitlink 必須一致;絕對 URL 供人讀 / 舊 mirror 模式)
  tools/fetch-external.sh      # 雙模式:submodule 更新/驗證、或(未轉者)舊 mirror 取得
  builder/<consumer>.sh        # 從 vendor/external/<name> 取用,不觸網
external repo:
  VERSION                      # 上游版本(如 volare / sky130 release tag)
  SOURCE.md / MANIFEST.sha256  # 逐檔溯源(上游 URL + sha256)與本 repo 分片 checksum
  <資料本體;每檔 < 100 MB — GitHub 單檔上限>
```

`tools/fetch-external.sh`(網路機):submodule 模式驗證對齊 / `EXTERNAL_UPDATE=1`
推進到遠端 main 並寫回 `EXTERNAL.txt`(**gitlink 要 `git add vendor/external/<name>`
後 commit**);舊 mirror 模式依 pin 以 `--depth 1` 取單一 commit 並驗 manifest。

- `tools/audit-offline.sh` 對已 pin 但 submodule 缺失/未初始化的 external 記 SKIP(帶理由),
  消費該 external 的元件即不在建置閉包;存在時驗 commit 對齊 pin + sha256。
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

### 3.2 內容與格式(已落地)

**格式:每個 library 一包 `.tar.gz`,切成 < 90 MB 的分片**,而不是解開的目錄樹:

- GitHub 單檔上限 100 MB → 分片切 90 MB(`sky130_fd_io`、`sky130_fd_sc_hd` 各 2 片)。
- gzip 而非上游 `.tar.zst`:離線機不必裝 zstd,`cat <name>.part-* | tar -xz` 兩平台皆可。
- repo 穩定在 391 MB、單一快照歷史;解開是 volare 原目錄
  (`sky130A/`、`sky130B/` → `libs.ref/<library>/{lef,lib,gds,spice,verilog}`、`libs.tech/…`)。
- 各 library 獨立成檔 → sparse/partial clone 可只取需要的(`common` 幾乎必取)。

溯源:上游資產以 volare release 的 asset sha256 驗過(8/8),轉檔來回逐位元組相同,
記錄在 repo 的 `SOURCE.md` / `MANIFEST.sha256`。core 的消費者(Phase 7)只做
「驗 manifest → 解到 `share/pdk/sky130`」。

## 3b. `eda-cad-builder-klayout`(已落地)

KLayout 原始碼 371 MB、完整自建需 Qt → 不進 core。external repo 存四個平台的官方
cp312 wheel(macOS arm64 / x86_64、manylinux aarch64 / x86_64,各 20–28 MB,未修改)+
PyPI digest 的 `MANIFEST.sha256` + `install.sh`(以套件自己的 `python3 -m zipfile`
解進 `<prefix>/lib/python3.12/site-packages`;不需要 pip,也不需要 unzip)。

實測(0.30.14 / darwin arm64 / 裝進 eda-cad-builder 自建 CPython 3.12.16):

- ✓ `klayout.db`(GDS/OASIS 讀寫、幾何、DRC 類 API)、`klayout.rdb`、`klayout.lib`(PEX)、
  `klayout.lay`(`LayoutView` / `LayoutViewBase`)、`klayout.pya` 相容層。
- ✗ **沒有 `klayout` 命令列執行檔、GUI 應用程式、console entry point**。以
  `klayout -b -r deck.lydrc` 呼叫的現成 DRC deck(含 ORFS 內附者)需要 CLI binary —
  要嘛另備官方 binary、要嘛自建,同樣放這個 external repo,core 不背。
- ⚠ **runtime 依賴由 core 補**:manylinux wheel 的核心 .so 全部 DT_NEEDED
  `libexpat.so.1`(manylinux 白名單不捆 expat)→ core 以 vendored expat 在 Linux 佈
  shared 進 `stage/lib`(builder/expat.sh);darwin wheel 指向 macOS 內建的
  `/usr/lib/libexpat.1.dylib`,無需處理。

### 3b-1. B5:klayout CLI binary(2026-12-13 源建實查)

wheel 無 CLI;**`-without-qt` 也不會有** — 0.30.14 的 `src/klayout.pro` 把
`klayout_main`(CLI 本體)關在 `!equals(HAVE_QT,"0")` 內,`.lydrc/.lylvs` 的
drc/lvs DSL 引擎被 `HAVE_RUBY` 開關控,tlGit 要 libgit2(`-noruby/-nolibgit2/
-without-qtbinding` 旗標存在)。真 CLI = **Qt + ruby + libgit2 + python 全建**:

- darwin arm64 實測:`brew qt`(qmake 只當 Makefile 產生器)+ `brew ruby`(4.0)+
  `brew libgit2`(mac 連結走 `MAC_LIBGIT2_INC/MAC_LIBGIT2_LIB` 環境變數,klayout.pri
  §git2)+ 本 suite CPython(-pyinc/-pylib)+ `-rpath '@loader_path/../lib'`;
  產物 = `bin/klayout` + `libklayout_*.dylib` ×13 + `db_plugins/` + `strm*` +
  `pymod/`(build.sh -bin/-build 隔離,repo 樹零 patch)。
- 佈署契約 = **external repo**(`eda-cad-builder-klayout` 加 `cli/<os>-<arch>/`
  子目錄 + install.sh 延伸 + MANIFEST.sha256 更新;builder/klayout.sh 偏好真
  binary、無 binary 時退回 shim)— 體積 ~90MB/平台(darwin 實測;linux-aarch64
  需容器內同名全建,列下輪)。binary 進 external repo(= 預建二進位,契約 §2)
  的 push 與 pin 更新待平台矩陣補齊後一次做。
- ngspice-sky130 模型面順帶消解:ADB 題型需連續模型(官方 = /opt/sky130/continuous;
  binned lib 對 w=128µm 查無箱)→ 本 suite sky130A 樹自帶
  `libs.tech/combined/continuous/sky130.lib.spice`(同族),verifier 已接線。

## 4. `eda-cad-builder-toolchain-riscv`

### 4.0 誰需要 GCC、能不能不要

- **本 suite 的 EDA 工具沒有任何一個需要 GCC cross**:工具全部用 host 的 `cc` / `c++` 建置
  (core 對 host 的唯一假設;實測 docker 驗證用 Ubuntu 24.04 的 GCC 13、macOS 用 clang)。
- 需要它的是 **「晶片要跑的軟體」**:把 C / 組合語言編成 RV32 指令記憶體,餵給 SERV /
  Ibex 的模擬或 FPGA 原型 — 即 Phase 9「改了 RTL 之後跑真程式」那條迴圈。
- 「與 OS 綁得緊」對了一半:**建置期**綁 host(libc、libstdc++、gmp/mpfr/mpc),所以
  darwin / linux 必須各自建、二進位不能通用 — 這正是它不進 core、且 external repo 得
  「存來源 + 建置腳本」而非「存一支二進位」的原因;**產物**(riscv32-unknown-elf)
  是 bare-metal ELF,不綁任何 OS。
- **版本壓低救不了體積**:GCC 12 的 tarball 與 14.2(92 MB)在同一量級,大小來自 GCC
  本身而不是新舊。

所以用「需要多像真編譯器」分級,由小到大,能停在哪一級就停:

| 級 | 內容 | 體積 | 能做什麼 |
|---|---|---|---|
| R0 | repo 內自帶的 RV32I/E 組譯器(python,數百行)| ~0 | 煙囪測試:add/load/store/branch/jal 真的在核裡執行 |
| R1 | binutils(`as`/`ld`/`objcopy`)— 來源 ~25 MB | < 100 MB,可進 core | 完整組合語言程式、objdump 反組譯(對照 RTL 行為)|
| R2 | 全套 GCC cross + picolibc | 數百 MB → external | C 程式、coremark、riscv-tests |

**建議:Phase 9 從 R0/R1 起步**(已足以讓 SERV/Ibex 基線「跑程式」),R2 列為
optional external,等真的有 C 程式需求再做;若做,版本取最舊仍支援 RV32E 的穩定版
並長期 pin,不追新。

### 4.1 R2(全套 GCC cross)體積實測(2026-12-13)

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

## 5. ORFS(OpenROAD-flow-scripts)怎麼切

26Q4 tarball 實測(482 MB 壓縮 / ~1.0 GB 解壓):

| 部分 | 解壓體積 | 去處 |
|---|---|---|
| `flow/scripts`(94 檔)+ `flow/Makefile` + `flow/util` + `flow/test` | **~1.3 MB** | **core** — 這才是「flow」本體 |
| `flow/designs/src`(設計 RTL) | 113 MB | core 取小設計子集(aes、gcd、ibex、ibex_sv、riscv32i、picorv32、ethmac、jpeg…,數 MB–數十 MB);ariane / bp / mock-alu / coyote 等大設計不進 |
| `flow/designs/<platform>/`(各平台 config、SDC、floorplan)| 149 MB | 只留對應 core 有 platform 的小設計目錄 |
| `flow/platforms/`(asap7 221M、sky130ram 213M、sky130hs 109M、gf180 108M、ihp 96M、sky130hd 20M、nangate45 10M)| 793 MB | **external** — 就是 PDK 資料:sky130hd/hs/ram/io 併入 `eda-cad-builder-pdk-sky130`,nangate45 → `eda-cad-builder-pdk-nangate45`,asap7 完整版 → `eda-cad-builder-pdk-asap7` |

單檔上限注意:GitHub 單檔 100 MB,platforms 內最大檔 98 MB(sky130ram LEF)、
69 MB(ihp io.gds、sky130hs lib)— 在上限內但貼邊;external repo 的
`MANIFEST.sha256` 要涵蓋,且以 `git gc --aggressive` 以外的常規壓縮即可。

ORFS 建置期依賴:python3 + pyyaml + jinja2(套件已有)、以及 `OPENROAD_EXE` /
`YOSYS_EXE` / `KLAYOUT_EXE` 三個環境變數指向本 suite 的 binary。core 的 ORFS component
是純腳本(無編譯):vendor 子集 → 佈進 `share/orfs`,`environment` 設變數,
`make DESIGN_CONFIG=…` 即可用。

**落地現況(2026-12-13,Phase 7 + A6)**:上表的 sky130hd 決策已執行 — platform 目錄
(21 檔,3.2 MB tarball)進 pdk-sky130 external repo、其餘不取(hs/ram/io 需求
未出現,維持「有需要再封裝」);ORFS 子集 = `vendor/src/orfs` 1.2 MB
(`flow/{Makefile,scripts,util,test}` + `designs/src/{gcd,riscv32i}` +
`designs/sky130hd/{gcd,riscv32i}`)。實績:sky130hd/gcd 以套件工具鏈
e2e(synth→P&R→GDS)+ Magic DRC 0 + netgen LVS match(verify 77 項;
signoff 走 Magic/netgen × sky130A,ORFS 內附 klayout DSL deck 需 CLI = B5)。
A6 加了第二個設計:**Ibex v2.1.0 × sky130hd**(`SYNTH_HDL_FRONTEND=slang` = 套件
yosys 內建 read_slang;ORFS 樹零 patch)— 設定三檔放 `tests/orfs/ibex/`、RTL 由
`builder/orfs.sh` 建置期自 vendored ibex + `tests/ibex/ibex_core.f` materialize 進
stage(不進 whitelist — vendor refresh 會蓋掉 authored 檔;詳 tests/orfs/README.md),
regression `e2e/orfs-ibex(-drc)` 追蹤。上游 26Q4 的 designs/sky130hd/ibex 本尊不取:
其 RTL 是上游自己的 ibex_sv 快照(與 vendored v2.1.0 重複),只參考其 config 數值。

## 6. `local-llm-server`(本機 LLM 伺服器 — 2026-12-27 搬出成獨立 repo)

> **決策(2026-12-27)**:本機 LLM 伺服器(llama.cpp daemon `llama-srvd` + DSH 外掛
> `@local/llama-server` + macOS 選單列 app + 基準迴圈)不是 EDA 工具鏈的一部分,
> 自 core 的 `dsh-plugins/llama-server/` 搬出成**獨立 public repo**,core 只留本節指標。
> 歷史以 `git subtree split -P dsh-plugins/llama-server` 保留(`f95387e`、`5419b91`)。

| 項目 | 位置 |
|---|---|
| repo | <https://github.com/ziyu4huang/local-llm-server>(public;本機 clone `~/proj/local-llm-server`,branch `main`)|
| DSH 外掛 | repo 內 `plugin/`(`@local/llama-server` v0.2.0);profile 以 `link:` 指向該目錄,`llama_server` 工具 + `/llama-server` + 側邊欄「Local LLM Server」頁 |
| daemon | launchd label **`local.llama-srvd`**(舊 `com.dsh.llama-srvd` 由 `bin/install.sh` 自動遷移);程式 `srvd/srvd.mjs`、CLI `~/.local/bin/llama-srvd` |
| 設定 | `~/.config/llama-srvd/{server.conf,registry.toml}`(多模型註冊表:qwen4-gguf 啟用、glimmer-15-30b / bge-m3 停用)|
| 模型檔 | `~/Models/local-llm-server/`(qwen4-35b-a3b Q4_K_M + mmproj、DFlash2 drafter、bge-m3;附 `SHA256SUMS.txt`;LM Studio 已完全移除)|
| 公開埠 | `http://127.0.0.1:1235/v1`(依請求 `model` 路由)、控制埠 `1237` |

core 端契約:**不再追蹤**任何 daemon / 外掛程式碼;需要動線(重裝、升級 runtime、跑基準)
一律進該 repo(`bin/bootstrap.sh`、`bin/llama-runtime`、`bench/bench.mjs`);README、
`docs/ROADMAP-zh-TW.md`、`docs/pitfalls.md` 與 lessons 帳本都在那裡。`dsh-plugins/llm-doctor`
(堆疊醫生)仍留在 core,與本 repo 無耦合。
