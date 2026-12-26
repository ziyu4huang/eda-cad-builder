# KLayout CLI 執行檔取得方式評估(B5)

> 2026-12-26 評估(B5:ORFS 內附 klayout DSL deck `.lydrc/.lylvs` 需要 `klayout`
> CLI binary;pip wheel 只有 Python 模組)。本文件是決策輸入,不改任何程式碼;
> 所有 repo 事實以「檔名:行號」引證據出處,web 事實附 URL。

## 0. 現況盤點(repo 事實)

### 0.1 wheel 面:Python 模組有、CLI 沒有

- `builder/klayout.sh:2-15`(檔頭契約):external repo mirror 的 wheel
  (0.30.14,cp312)「**不含** klayout CLI binary 與 GUI」;shim 只提供
  `-b -v -r <py> -rd k=v` 的 python 腳本批次面;「Ruby deck(.lydrc 內 Ruby
  語法)不支援 — 該類需求需完整 klayout 應用程式」(klayout.sh:14-15)。
- `docs/external-repos.md:113-116`(§3b):「✗ **沒有 `klayout` 命令列執行檔、
  GUI 應用程式、console entry point**」;PyPI wheel METADATA 實查
  (`klayout-0.30.14.dist-info/METADATA`):`License: GPL-3.0-or-later`、無
  entry_points.txt — 模組是 import-only,不裝任何命令。
- 實測(本 worktree stage 樹,darwin arm64):
  `output/stage/bin/klayout -v` → `KLayout 0.30.14 (python-module shim; no GUI)`;
  `klayout -b -rd … -r …/sky130hd.lydrc` → rc=2「僅支援 python 腳本
  (.py/.lym)」(builder/klayout.sh:90-93 的 case 守衛)。
  模組可 import 的子套件 = db/dbcore/lay/lib*/pex/pya/rdb/tl(實測 dir()),
  **無任何 DRC/LVS DSL 引擎入口**(`klayout.drc/.lvs/.macro/.script` 全 absent;
  dbcore.pyi 無 Drc* 類別)— 見 docs/pitfalls.md:225 的實查結論。

### 0.2 ORFS 端:deck 是怎麼被呼叫的

- `vendor/src/orfs/flow/Makefile:779-786`:`6_drc.lyrdb` 規則
  `$(SCRIPTS_DIR)/klayout.sh -zz -rd in_gds=… -rd report_file=… -r $(KLAYOUT_DRC_FILE)`;
  `:800-808`:`6_lvs.lvsdb` 規則同款(`-b -rd in_gds=… -rd cdl_file=… -r $(KLAYOUT_LVS_FILE)`)。
- `vendor/src/orfs/flow/scripts/klayout.sh:3-9`:`$KLAYOUT_CMD -v` 版本探測先行
  (pitfalls.md:190 記錄過這個探測殺過 shim),然後透傳所有參數。
- `output/stage/share/orfs/flow/platforms/sky130hd/config.mk:150,154`:
  `KLAYOUT_DRC_FILE = $(PLATFORM_DIR)/drc/$(PLATFORM).lydrc`、
  `KLAYOUT_LVS_FILE = …/lvs/$(PLATFORM).lylvs`。
- deck 本體是 **KLayout DSL 包在 XML macro 殼裡**(`<interpreter>dsl</interpreter>`、
  `<dsl-interpreter-name>drc-dsl-xml</dsl-interpreter-name>`,
  sky130hd.lydrc:15-16 / sky130hd.lylvs:15-16),內文是 KLayout DRC/LVS
  DSL 語法(非 Ruby、非 Python)。執行它需要 KLayout 應用程式的 DSL 直譯器
  (`src/drc`、`src/lvs` 子目錄)— 上游 `src/klayout.pro:22-24`
  `equals(HAVE_RUBY, "1") { SUBDIRS += drc lvs }` 與
  `:27 !equals(HAVE_QT,"0") { SUBDIRS += klayout_main … }`(github v0.30.14 tag 實查)。
- 環境接線:`tools/verify.sh:1388`、`tools/regression.sh:277`、
  `tools/agentbench/verifiers/orfs-sky130.sh:61` 都 export
  `KLAYOUT_CMD=$STAGE_ROOT/bin/klayout KLAYOUT_EXE=…`(同一個 shim 同時當兩個變數)。
  ORFS 26Q4 的 flow 樹本身只讀 `KLAYOUT_CMD`(Makefile:726-727 的 check-klayout);
  `KLAYOUT_EXE` 在 vendored flow 樹內無引用點(grep 實查)— 是 environment/
  下游 script 層的介面(builder/orfs.sh:19 註解)。

## 1. 選項評估

### 選項 1:源建 KLayout(Qt 全建)— 已完成 darwin 實測,linux 待補

**上游事實**:0.30.14 的 `src/klayout.pro` 把 `klayout_main`(CLI 本體)關在
`!equals(HAVE_QT,"0")` 內;`drc/lvs` DSL 引擎子目錄關在 `equals(HAVE_RUBY,"1")`
內;tlGit 要 libgit2。`build.sh` 有 `-without-qt`(「Qt-less build of the core
libraries (including pymod)」implies `-without-qtbinding`)、`-noruby`、
`-nopython`、`-nolibgit2` 旗標(github v0.30.14 `build.sh:97,149,172,215` 實查)。
**repo 已實測過 `-without-qt` 全綠但沒有 CLI 本體**(docs/pitfalls.md:225;
docs/external-repos.md:123-126「真 CLI = Qt + ruby + libgit2 + python 全建」)。

**repo 已有的資產**:`tools/make_klayout_cli.sh`(107 行,2026-12-13 darwin arm64
跑通)就是這個選項的完整組裝產生器:來源 tarball(skip-existing)→
`build.sh -qmake <brew qt> -python <stage python> -pyinc/-pylib -ruby <brew ruby>
-rpath '@loader_path/../lib' -bin -build` → 攤平 `.app/Contents/MacOS/klayout` →
`install_name_tool` 改 `@rpath/<name>` + ad-hoc 重簽 → wrapper(DYLD_LIBRARY_PATH +
PYTHONHOME)→ 正典驗證(`-v` + ORFS sky130hd.lydrc × gcd GDS,make_klayout_cli.sh:88-96)。
`builder/klayout.sh:142-163` 已接好「mirror 有 `cli/<os>-<arch>/` 就取代 shim」的
偵測段;external-repos.md:133-137 記錄佈署契約 = external repo 加
`cli/<os>-<arch>/` 子目錄 + install.sh 延伸 + MANIFEST.sha256 更新。
**離線契約相容**:源建腳本在網路機跑(make_klayout_cli.sh 檔頭「網路機」;來源
tarball 從 github release 抓),產物 commit 進 external repo → 離線端只讀 mirror,
與 vendor/MANIFEST.txt / EXTERNAL.txt pin 契約一致(鐵則 1)。
**授權**:GPL-3.0-or-later(PyPI METADATA 實查 + github v0.30.14 LICENSE 檔頭
「GNU GENERAL PUBLIC LICENSE Version 3」)+ klayout.de 授權頁「GPL version 2 or
any later version … in compliance with the requirements for using the Qt open
source licence」(https://www.klayout.de/staging/license.html)。 redistributed
binary 的 GPL 義務見 §2 的授權問題。
**維護成本**:上游版本升級 = 重跑組裝器(來源 pin 更新 → rebuild → 重簽 →
MANIFEST 更新);darwin 配方已固化,linux-aarch64 配方 = 容器內 apt qt5/ruby/
libgit2-dev 同構一輪(make_klayout_cli.sh:105-106 註記)。
**工作量**:darwin 端 ≈ 0(腳本已在,跑一輪 + push external repo + pin 更新);
linux 端 ≈ 0.5-1 人日(容器配方一輪 + 兩平台 verify);文件/門更新 ≈ 0.5 人日。
**風險**:build-time 依賴(qt/ruby/libgit2)是「網路機機器級前提」,不進 repo →
重建可重現性依賴那台機器環境(或容器化 linux 端補齊);`-without-qt` 的教訓
(pitfalls.md:225)說明上游旗標語意會咬人,全建路徑已繞開。

### 選項 2:官方預建 binary 放 external repo

**上游事實**:klayout.de 下載頁有 macOS arm64 dmg(qt5MP 標籤綁特定 macOS 版
26.1/27.2)、CentOS RPM(x86_64 only)、Windows;Linux 官方 binary **無
aarch64**(docs/core-external-split-plan-v2.md:121-127 的矩陣已查:「Linux 僅
x86_64 … 無 linux-aarch64」;https://www.klayout.de/build.html 實查)。
**平台覆蓋**:darwin arm64 ✓(dmg 內有 klayout 本體,但綁官方 build 環境的
dylib 依賴);linux arm64 ✗ → 铁則 4「兩平台 green」破功一半 — Linux 端無論
如何要源建(選項 1),選項 2 只能當 darwin 端的捷徑。
**授權**:與選項 1 同(GPL-3.0-or-later / GPL-2+);**GPL 對「 redistribute
未修改 binary」的要求 = 附完整對應源碼 + 授權聲明**,repo 已以 pin 引用上游源
(github tag),义务不重;真正的问题是 §2 的「binary 進 git 的體積/契約」面。
**維護成本**:最低(下載 + sha256 + push),但版本節奏綁官方發佈;macOS dmg
綁 OS 版標籤,舊 macOS 相容未驗(core-external-split-plan-v2.md:127)。
**工作量**:≈ 0.25 人日(darwin 端);但 linux 端缺口使它作為「完整方案」不成立。
**風險**:官方 binary 的 runtime 依賴面不透明(pitfalls.md:194 的通則:預建
二進位要 ldd 全數盤點);dmg 拆出的本體依賴官方 build 環境的 Qt/Ruby/Python
版本,與本 suite 自建 CPython 3.12 不同調。

### 選項 3:加深 shim(python 模組跑 deck)

**實測**(本 worktree):wheel 0.30.14 的 python 模組無 DRC/LVS DSL 引擎
(`klayout.drc/.lvs/.macro/.script` absent;dbcore.pyi 0 個 Drc* 符號);
ORFS 26Q4 的 deck 是 DSL 語法包 XML 殼,`-r <deck>.lydrc` 在 shim 下 rc=2。
上游 KLayout issue #1772(「running ruby (drc) macro from standalone python
module」,closed)確認 python 模組不含 ruby/DRC 引擎
(https://github.com/KLayout/klayout/issues/1772)。
**但是 — 上游 ORFS 已經走了一條更好的路**:ORFS PR #4757(2026-11-16 merged)
把 ORFS 自己的 sky130hd DRC/LVS deck **改寫成 Python**(`flow/platforms/
sky130hd/drc/sky130hd_drc.py`、`lvs/sky130hd_lvs.py`,master 實查),並附
`flow/util/klayout_drc.py` 執行器 — 在 **pip klayout python 模組**上實作
KLayout DRC DSL 語意的 Layer/region 運算層(「Translated line by line from
KLayout's DRC language」,檔頭自述)。即「deck 本尊」在 upstream main 已不需要
CLI;本 repo pin 的 26Q4 還是舊 DSL deck(vendor/src/orfs 實查:Makefile:779-808
走 `-r $(KLAYOUT_DRC_FILE)`)。
**含義**:選項 3 的「加深 shim」正確形态不是擴 shim,而是**跟 upstream 升級
deck 形態**:等/選 ORFS 新版(或 backport 三個 py 檔)→ DRC/LVS 直接跑在現有
wheel 模組上,零 binary、零建置。代价 = 失去「26Q4 官方 DSL deck 本尊」的
對照性(與 docs/core-external-split-plan-v2.md:174 的替代案 (b) 同型:「pymod
轉譯 deck … 代價是失去官方 deck 本尊的對照性」)。
**工作量**:backport 三個 upstream py 檔 + Makefile 接線改動 ≈ 0.5-1 人日
(含兩平台 verify);但動的是 vendor/src/orfs whitelist 內容與 ORFS Makefile
語意 — 違反「ORFS 樹零 patch」的現行原則(builder/orfs.sh 檔頭、todo.md B4),
需要 lead 決策是否開這個口子。
**風險**:低技術風險、高契約風險(動 whitelist 樹);upstream deck 的授權標頭
自述「Distributed under GNU GPLv3」— 收進 repo 時 GPL 義務同 §2。

### 選項 4:現狀(Magic/netgen × sky130A 替代)

**repo 事實**:tests/orfs/README.md:55-60「本 gate 的 DRC/LVS 改走 Magic +
netgen × volare sky130A — 這正是 sky130 MPW 的開源 signoff 路徑」;verify.sh:1403-1431
兩閘(Magic DRC 0、netgen LVS "Netlists match uniquely")已是登錄 gate
(tools/verify-gates.tsv:131-132)。
**實際失去什麼**:
- ORFS 官方 DSL deck(`.lydrc/.lylvs`)的「上游原版對照」跑不起來 — Magic
  sky130A tech 的規則覆蓋與 KLayout DSL deck 的規則覆蓋不完全等價(Magic 是
  另一套 DRC 實作;實證上 Magic DRC 0 已達成,見 todo.md:52-56 B4)。
- LVS 的裝置級比對(串疊電晶體合併腳表示 vs CDL 逐一裝置)= 已知限制
  (tests/orfs/README.md:41-53;todo.md B7),與 KLayout CLI 有無無關 —
  KLayout LVS deck 也是 gate 級語意,不解決 B7。
- ORFS flow 的 `make drc`/`make lvs` 目標在 KLAYOUT_DRC_FILE 非空時會真的
  執行 deck(verify.sh 只跑 `make all gds`,不跑 drc/lvs 目標)— 現狀下這兩個
  目標未被驗證路徑觸及,「DRC not supported on this platform」分支
  (Makefile:786-788)也不會觸發(因 KLAYOUT_DRC_FILE 非空 → 走 deck 分支 →
  shim rc=2 → make 紅)。實查:verify.sh 的 ORFS e2e 只到 `all gds` +
  `6_final.cdl`(verify.sh:1391-1393),未跑 drc/lvs 目標 — 現狀自洽。
**工作量**:0。**風險**:零(現狀即現行 green 狀態);代價 = B5 永久 open,
「deck 本尊」對照性永久缺席。

## 2. 比較表

| 選項 | 取得方式 | 離線契約相容性 | 授權 | 維護成本 | 預估工作量 | 風險 |
|---|---|---|---|---|---|---|
| 1. 源建(Qt 全建) | `tools/make_klayout_cli.sh` 網路機全建 → external repo `cli/<os>-<arch>/` → mirror pin | ✓ 完全相容(產物 commit,離線端只讀;铁則 1/3 慣例) | GPL-3.0-or-later(binary redistribution 義務見下) | 中:上游升級 = 重跑組裝器;darwin 配方已固化 | darwin ≈0(腳本已在);linux-aarch64 +0.5-1 人日;文件/門 +0.5 人日 | 低-中:build-time 依賴(qt/ruby/libgit2)是機器級前提;旗標語意教訓已在案(pitfalls:225) |
| 2. 官方預建 binary | klayout.de 下載 dmg/RPM → external repo | △ darwin 可;linux-aarch64 **官方無** → 铁則 4 破功 | 同左(GPL);未修改 binary redistribution 需附源碼/聲明 | 低(下載+sha256),但綁官方節奏 | ≈0.25 人日(darwin 端);作為完整方案不成立 | 中:binary runtime 依賴面不透明;macOS dmg 綁 OS 版標籤;linux 缺口 |
| 3. 加深 shim / deck 轉譯 | (a) 擴 shim 跑 DSL deck:不可行(引擎不在模組內,issue #1772);(b) backport ORFS master 的 python deck(PR #4757) | (b) 相容(deck 是 source,進 whitelist 樹) | deck 檔頭自述 GPL-3;模組 GPL-3.0-or-later | 低-中:跟 upstream ORFS 節奏 | 0.5-1 人日(backport + Makefile 接線 + 兩平台 verify) | 高契約風險:動「ORFS 樹零 patch」原則;失去 26Q4 官方 deck 本尊對照 |
| 4. 現狀(Magic/netgen × sky130A) | 不做 | ✓(現行 green) | 無新增 | 零 | 0 | 零技術風險;B5 永久 open,deck 本尊對照永久缺席 |

**授權問題(不決定,列給 lead)**:KLayout 本體 = GPL-3.0-or-later(github v0.30.14
LICENSE 實查;PyPI METADATA `License: GPL-3.0-or-later`;官方授權頁自述
「GPL version 2 or any later version」— 兩處表述不一致,官方頁明言這是
「in compliance with the requirements for using the Qt open source licence」)。
官方授權頁的「scripts DO NOT count as derived work」放寬解釋**只 covers scripts,
不 covers C++ 程式碼 reuse**(授權頁末段明言)。本評估所有選項都不改 KLayout
C++ 原始碼(零 patch),所以 GPL 義務集中在「redistribute 未修改/修改後 binary
或源碼樹」的聲明義務上 — 這與 repo 現有 wheel external repo 的處境相同
(eda-cad-builder-klayout 已存 4 個平台官方 wheel = 已 in the business of
redistributing GPL binaries);選項 1/2 不引入新的授權類別,只增加一個平台形態。
**需要 lead 確認的問題**:① external repo 內放源建 binary 是否需要附
corresponding source(上游源以 tag pin 引用是否足夠);② 選項 3(b) 收
upstream GPL deck 進 whitelist 樹的聲明方式。

## 3. 建議

**主案 = 選項 1(源建,Qt 全建),linux-aarch64 補容器配方;選項 2 不上;
選項 3 列為 upstream 跟進時的替代案;選項 4 是選項 1 落地前的現狀,不動。**

理由:
1. 選項 1 是**唯一同時滿足「兩平台 green」(铁則 4)與離線契約(铁則 1)**的路徑,
   且 darwin 端配方已固化在 `tools/make_klayout_cli.sh`、builder 接線已在
   `builder/klayout.sh:142-163`、external 契約已在 docs/external-repos.md §3b-1 —
   剩的是 linux 端一輪與 push/pin。
2. 選項 2 的 linux-aarch64 缺口是结构性的(官方只發 x86_64 RPM/DEB),不能
   作為主案;作為 darwin 端省建置時間的補充也不划算(引入第二個取得形態 =
   第二條維護路徑)。
3. 選項 3(b) 在技術上是最省的终局(upstream 已把 deck 轉 python),但現在動
   vendor/src/orfs 違反「ORFS 樹零 patch」原則,且 ORFS 下次升版會蓋掉 —
   列為「upstream 升級到含 PR #4757 的版本時」的自然跟進,不搶選項 1 的位。
4. 選項 1 與選項 3(b) 不互斥:CLI binary 落地後,ORFS 升級時 deck 形態自然
   過渡,兩條路都通。

## 4. 下一步(選項 1 落地清單)

1. **linux-aarch64 源建一輪**:`tools/make_klayout_cli.sh` 同構配方於
   oss-eda-ubuntu-prereq 容器(apt qt5/ruby/libgit2-dev;make_klayout_cli.sh:105-106
   已註記);產物 `vendor/external/klayout/cli/linux-aarch64/`。
2. **external repo push**:`eda-cad-builder-klayout` 加 `cli/<os>-<arch>/`(darwin
   arm64 產物已可由 make_klayout_cli.sh 生成)+ install.sh 延伸 + MANIFEST.sha256
   更新 → push → core 更新 submodule pin(vendor/EXTERNAL.txt 文件性記錄同步)。
3. **builder/klayout.sh**:偵測段已在(:145-163),需補 linux 端佈署面
   (ELF 的 RPATH/RUNPATH 修整 vs darwin 的 install_name_tool;目前 :151 只寫
   dylib glob)— 實測 linux 產物形態後收斂。
4. **verify gates**:新 gate「klayout CLI binary 跑 ORFS sky130hd.lydrc × gcd GDS
   → 6_drc.lyrdb 產物非空」+ 負控;`tools/verify-gates.sh capture` 重捕(閘數
   130 → 131+,README/AGENTS 的「N 項」表述跟著更新);tests/orfs/README.md
   的「DRC 的 deck 差異」段更新。
5. **文件**:docs/todo.md B5 勾銷(完成即刪列慣例);docs/offline-rebuild.md klayout
   列補 CLI 形態;docs/pitfalls.md 若踩新坑當場記錄。
6. **回歸**:兩平台全量 verify + regression baseline 重產(閘數變化會動
   docs/regression-baseline-*.md)。

## 5. 各選項工作量摘要

| 選項 | 工作量 | 備註 |
|---|---|---|
| 1 源建 | darwin ≈0(腳本已在,跑+push+pin);linux +0.5-1 人日;gates/docs +0.5 人日 | 主案 |
| 2 官方 binary | ≈0.25 人日(darwin only) | linux 缺口 → 不成立為完整方案 |
| 3 shim/deck 轉譯 | 0.5-1 人日(backport) | 契約風險高;列為 upstream 跟進案 |
| 4 現狀 | 0 | 現行 green 狀態 |
