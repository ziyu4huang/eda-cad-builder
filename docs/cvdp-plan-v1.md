# CVDP 轉錄計畫(v1)— VerilogEval 的替代與 E4 前置

> 2026-12-13 初稿。**決策:VerilogEval 放棄**(題型 = 太簡單的 code completion;
> CVDP 是同一 NVlabs 的直系後繼,2025 公開後已是開源 SV agent benchmark 的事實
> 標準)。本計畫回答:(1) 為什麼是 CVDP、備選為何不選;(2) E4(cocotb 2.0.1 +
> pytest 8.3.2)的落地形態;(3) 轉錄管線與選題;(4) 分數重現。
>
> 上位文件:[agent-benchmarks.md](agent-benchmarks.md) §1.1(CVDP 查證)、§3.3
> (variants 守則)、§5(AB1/AB2 分階)、[../tools/agentbench/README.md]
> (../tools/agentbench/README.md)(harness 契約)、[todo.md](todo.md)(E2/E4)。

## 0. 心智模型(一句話)

> 題目資料 = 網路機抓 → 鐵則 3 產生器 → committed taskpack;**執行與評分完全離
> 線**。cocotb 2 以 variant 進場;E4 決策(2026-12-13 定案,§3)= **CVDP 評測面
> 長期走 variant(cocotb2 verifier),core pin 1.9.2 不動** — 原本「鑑別消解後拆」
> 的預設被推翻:CVDP 題目 TB 本身 require cocotb 2(`unit=`),variant 不是待拆
> 腳手架而是評測層的常駐 pin(不進 stage/pack,與工具鏈 core 分道,單一
> streamlined 主鏈不受影響)。

## 1. 為什麼是 CVDP(決策紀錄 + 備選對照)

| 備選 | 判決 | 理由 |
|---|---|---|
| VerilogEval | **放棄** | 題型太簡單(組合/時序小 module completion);CVDP 是其直系後繼 |
| **CVDP** | **主線** | 783 題 / 13 類 + heavy agentic 集;雙授權(非代碼 CC BY 4.0 / 代碼 Apache-2.0,2026-12-13 LICENSE 實查更正);HF 公開;pin 恰好貼我們的 stack(見 §2);分數可與公開榜對照 |
| CLOSER-Bench | 格式標竿,不轉錄 | **repo 未公開**(僅 arXiv)— 沒得轉;其預算分級 + G 閘格式由 AB3 自建 sky130 任務包沿用 |
| VeriScope | 後備 | NeurIPS 2026、568 題公開;但 40% 權重是 LLM 評審(永在離線圍外),只收 60% 功能面 |
| PDAgent-Bench | 低優先 | 公開但主榜 = 單輪問答/腳本,非 agentic;全流程部分靠 PlaceReasoner/analog suite |
| Analog Design Bench | 後段 | HF 公開、ngspice+SKY130 近可跑;等前端線收口 |

## 2. 已查證事實(agent-benchmarks.md §1.1)

- 規模:783 題 / 13 類(生成、驗證、除錯、重用、規格對齊…);另有 heavy agentic
  集(真 repo 以 git bundle 交付,agentic 在 docker 內動檔案)。
- 評分:Pass@1(多重取樣)、Pass@k;理解題用 BLEU/ROUGE + LLM 評分。
- 工具鏈 pin:**Icarus v13_0(= 我們的 pin)、Verilator v5.038(我們 5.x)、
  Yosys 0.40(我們 v0.71 更新)、cocotb 2.0.1、pytest 8.3.2**;商業題需 Xcelium。
- 授權/來源:**雙授權(2026-12-13 LICENSE 實查)** — dataset 非代碼 = CC BY 4.0、
  dataset 代碼(TB/harness)= Apache-2.0、第三方題材 NOTICE 逐組件歸因;HF
  `nvidia/cvdp-benchmark-dataset`(reference 不公開);repo `NVlabs/cvdp_benchmark`;
  arXiv 2506.14074。

### 2.1 HF dataset 實查(2026-12-13;§7 前三項未知全部解消)

- **檔案面**:版本化 jsonl(v1.1.0 最新)× 六 configs = nonagentic / agentic /
  agentic_heavy × commercial / no_commercial(comprehension 已註解掉);
  `no_commercial` = 非 Xcelium 面 = 我們的轉錄對象。另有
  `cvdp_v1.1.0_agentic_heavy_…_public/` 目錄(heavy 集)。
- **nonagentic_code_generation_no_commercial = 302 題**(5 cid × easy/medium:
  cid002 48/46、cid003 41/37、cid004 30/25、cid007 22/18、cid016 21/14)。
- **schema**:每題 = `id` + `categories` + `harness.files` + `input{context,prompt}`
  + `output`(response 與 reference 檔 = **空字串,官方就抽掉** — 評分本來就不
  靠 reference 對比)。`harness.files` = docker-compose.yml(`__OSS_SIM_IMAGE__`
  佔位)+ `.env`(SIM=icarus、VERILOG_SOURCES、TOPLEVEL、MODULE)+ `test_runner.py`
  (**`from cocotb_tools.runner import get_runner` = 2.0 官方 runner**)+
  **cocotb python TB(題題自帶)+ harness_library.py**;cid016 等另有 synth.py /
  lint.py(綜合 / lint 題型 harness)。
- **評分 = cocotb TB pass/fail(results.xml)**,機判、無 LLM 評審 — 302 題
  **全部可離線機判**(§7「可機判比例未知」解消:nonagentic 面 = 100%)。
- **context 分布**:169 題純 prompt(自含規格)、133 題帶 1 個待修/擴充的 `.sv`。
- **cocotb 2 = CVDP 硬需求(實證)**:221/302 TB 用 `Timer(…, unit=)`(2.0 改名,
  docstring 明載 renamed from `units`);cocotb 1.9.2 對 `unit=` = TypeError。
  **零題**用 1.9 的 `units=`。

## 2.5 其他 Agent IC 設計 benchmark 的接續路線(計畫覆蓋面)

本計畫的轉錄主線 = CVDP,但 harness(taskpack 契約 + verifier 插件制)是
**benchmark-agnostic** — 每個新 benchmark = 新 taskpack 目錄 + 新 verifier 檔,
不改 harness 本體。各家的接續與前置:

| benchmark | 接續 | 前置 | 預定階段 |
|---|---|---|---|
| **CVDP** | 本計畫主線 | E4(cocotb 2 + pytest) | AB1b/AB2 |
| **CLOSER-Bench** | **repo 未公開** → 只當格式標竿;自建 sky130 任務包(ORFS 設計 + 注入時序違規,預算分級 + G 閘) | ORFS sky130hd ✅、Magic/netgen ✅ | AB3 |
| **PDAgent-Bench 主榜** | **不做** — 主榜是單輪問答/腳本(非 agentic),且 vendor 題(Innovus/ICC2)在離線圍外 | — | — |
| PlaceReasoner(PDAgent 的 agentic 部分) | 轉錄候選 | Nangate45(先 core 10MB 子集,split-plan #3) | AB3 後 |
| PDAgent analog layout suite(22 顆 SKY130 電路) | 轉錄候選 | B5 klayout CLI、netgen ✅、ngspice+SKY130 models ✅ | B5 之後 |
| **VeriScope** | 部分轉錄 — 60% 功能面可離線;40% LLM 評審永在圍外 | 同 CVDP 管線 | AB1b 之後 |
| **TicTacBench** | 僅匿名 repo → 轉錄受限,候選 | LibreLane(split-plan #2)、sby ✅ | LibreLane 落地後 |
| **Analog Design Bench** | 轉錄候選(HF 公開) | ngspice + SKY130 models ✅、隔離 verifier | AB4 |
| **ICLayout-Bench** | 92 公開題可轉錄 | 開源 PDK 子集(sky130/gf180)、klayout CLI? | 後段 |
| **AnalogLayoutWorld** | 暫緩 — **repo 未開源**;開源後接 | gdsfactory(wheel-external)、B5 | 開源後 |

與二手摘要的出入(查證更正,詳 agent-benchmarks.md §1.4):PDAgent-Bench 現為
**343 題**且主榜**非 agentic**(無「10 個全流程專案 TinyRISCV/AES-256」);ICLayout-Bench
是 **165 題 / 13 PDK**(92 公開),不是「92 題 / 4 PDK」;CLOSER-Bench 與
AnalogLayoutWorld 的 **repo 都尚未公開** —「能轉錄」與「想轉錄」要分開。

SERV 的定位(與摘要一致):SERV 不是 benchmark,是本 repo 的**工具鏈載體**
(真設計基線);在 CLOSER 格式的自建任務裡它可以當被測 DUT,兩個角色不衝突。

## 3. E4:cocotb 2.0.1 + pytest 8.3.2 的落地形態

- **variants 並存(§3.3)**:cocotb 2.0.1 + pytest 8.3.2 side-install 到 stage 獨立
  目錄(如 `share/python-variants/cocotb2/`),以 `PYTHONPATH` 前綴切換;**不動 core
  pin(cocotb 1.9.2)**。既有 cocotb gates 全走 1.9.2,行為零變。
- **vendor 面**:cocotb 2.0.1 + pytest 8.3.2(+ pytest 依賴 iniconfig/pluggy/
  packaging 等,先盤點)進 `tools/vendor.sh` + MANIFEST;安裝寫新 builder 腳本或
  pypkgs.sh 加段(variant 目錄不進 pack 主體,作為鑑別腳手架)。
- **鑑別測試**:既有 cocotb fixtures(verify 的 counter 1..5、SERV cocotb gate)
  在兩版本下各跑一遍,差異逐筆歸類(工具能力 / 題目側 / 我們的包裝)— 同 E3 方法。
- **消解決策點**:CVDP 轉錄若證明 2.0.1 為必要(pytest runner 形態、API 面)→
  「升 core pin」例外條件成立(§3.3 守則「不為單一 benchmark 改 core pin」的例外 =
  benchmark 本身是主線目標,即本計畫);否則 variant 留在 harness 層。
- **已知風險**:cocotb 2 的 runner 重寫(pytest 整合)與 iverilog VPI 註冊面變化 —
  先用一支最小 fixture 在 2.0.1 + iverilog 下驗通再展開。

**E4a 落地紀錄(2026-12-13 晚)**:組件 `cocotb2-variant`(unit B)→
`_variants/cocotb2/`(gitignored,不進 stage/pack)。裝法 = 無 pip:
`setuptools.build_meta`/`flit_core.buildapi` 直接建 wheel → zipfile 解壓
(builder/cocotb2-variant.sh;backend 依 pyproject 分派,hatchling 不接)。
裝序 = flit_core → packaging → setuptools_scm → iniconfig → pluggy → pytest
→ cocotb2(PYTHONPATH 前綴讓每步看見已裝伙伴)。踩雷與修法 = pitfalls「E4a」兩列
(setuptools 複製式安裝丟 entry_points.txt;scm 版本機制 + PEP 639 classifier)。
**E4b 鑑別筆記**(fixture tests/cocotb2_variant/;2026-12-13 完整鑑別):

| # | 差異 | 面向 | 歸類 |
|---|---|---|---|
| 1 | runner 搬家:`cocotb.runner` → **`cocotb_tools.runner`**(套件拆分)| runner import | 工具能力 |
| 2 | runner API 改名:`sim_build` → **`build_dir`** + 新增 `test_dir`(results.xml 落 test_dir)| runner API | 工具能力 |
| 3 | env 改名:`MODULE` → **`COCOTB_TEST_MODULES`**、`TOPLEVEL` → **`COCOTB_TOPLEVEL`**;**舊名 = 硬錯誤**(`RuntimeError: COCOTB_TEST_MODULES … not defined`),非無聲忽略;`TOPLEVEL_LANG` **不變** | 啟動契約 | 工具能力 |
| 4 | 直譯器發現:**`PYGPI_PYTHON_BIN`**(新,必要)+ **`LIBPYTHON_LOC`(仍必要)** — runner 經 find_libpython 自動補,手動 vvp 流要自帶;缺任一 = bootstrap `dlopen("")` 炸(utils_dyn_open 空名)| 啟動契約 | 工具能力 |
| 5 | **1.9 時代 TB 原碼零改寫相容**:counter(count_five)與 SERV(serv_add_sw,x3=12 @ cycle 141)兩真 fixture 於 2.0.1 全綠 — `@cocotb.test()`/`Clock`/`start_soon`/`Timer(units=)`/`BinaryValue.binstr` X-safe 技巧/`COCOTB_RESOLVE_X` 全不變 | TB API 面 | **題目側 = 零改寫** |
| 6 | VPI 載入面不變:`vvp -M <libs> -m libcocotbvpi_icarus` 同 1.9;`.vpl` 副檔名兩版同名(非差異 — 初判「.so→.vpl」已排除)| sim 載入 | 無差異 |
| 7 | 上游品質訊號:env 錯誤路徑有內部 bug(`RegressionManager` 無 `_running_test` → AttributeError 蓋掉原訊息);正常路徑不受影響 | 上游觀察 | 記錄 |

**對手動流的結論**:cocotb 2.0.1 的經典 `iverilog → vvp -M … -m` 流**仍在**,只是
env 契約換新(#3/#4)— 手動流契約 = `PYGPI_PYTHON_BIN` + `LIBPYTHON_LOC` +
`COCOTB_TEST_MODULES`/`COCOTB_TOPLEVEL` + `TOPLEVEL_LANG` + `PYTHONPATH` 前綴
variant。runner 為官方路(2.0 移除 Makefile flow)。

**Pin 決策(2026-12-13 定案;執行驗證 = E4b fixtures + AB2 種子控制組 + 全量 run)**:
CVDP 題目 TB **本身就 require cocotb 2** — 221/302 用 `unit=`(§2.1),cocotb 1.9.2 對
`unit=` = TypeError → 2.0-only API 已現形,「例外條件」成立(benchmark 本體 =
本計畫主線)。**決策:CVDP 評測面走 variant(cocotb2 verifier),core pin 1.9.2
不動** — 不升 core pin,理由:(1) 既有 cocotb gates 全走 1.9.2,零變動零風險;
(2) 評測與工具鏈各用各的 pin,單一 streamlined 工具鏈不受 variant 汙染(variant
不進 stage/pack);(3) cocotb 2 的 sim 載入面與 1.9 全同(E4b #5/#6:1.9 時代
TB 原碼零改寫、VPI `.vpl` 同名)= variant 承載無技術懸念。harness 的 cocotb2
verifier 走 runner 形態(官方路;CVDP 自帶的 test_runner.py 同款)。這是 §3.3
「不為單一 benchmark 改 core pin」的常駐例外:benchmark 主線的 pin 落在**評測
層**(harness verifier + variant),不是工具鏈 core — §3.3 守則 4 的「拆腳手架」
對 CVDP 不適用,variants 目錄收「評測層常駐 pin」一項,其餘差異仍走暫時鑑別。

**決策的執行驗證**(2026-12-13):E4b counter + SERV 兩真 fixture 於 2.0.1 全綠
(§3 表);AB2 種子管線控制組 — penc(plusargs sweep)good→PASS/bad→FAIL/兩次
run 零差、16qam(params)100 測例 PASS、CLA_0005 手解(context 修復流)100 測例
PASS、scrambler_0001(param_sweep 兩輪 build)機械面驗證 — 全數走 cocotb2
verifier(variant 路徑)達成。

## 4. 轉錄管線(鐵則 3)

- **產生器**:`tools/make_cvdp_taskpack.sh`(比照 `make_asap7_pnr_fixture.sh`:
  網路機抓 → trim → 成品 commit;來源快取 `vendor/src/cvdp-fixture/`)。
  HF 抓取用 `huggingface_hub snapshot_download`(網路機需求,離線端零觸網)。
- **選題策略 v1**:分層樣本先行 — 每類 1–2 題、只收非 Xcelium、可機判的功能題
  (~15–30 題)驗整條管線;管線綠後全量(783 中可離線機判者)。
- **taskpack 對應**:CVDP 題 → `tools/agentbench/taskpack/cvdp/<id>/`:
  `task.yaml`(verifier:`sim-iverilog` 或新 `cocotb2` verifier;private = CVDP
  testbench/reference;public = 題目 statement)、`hidden[]` 記 private 輸入清單
  (污染檢查用)。
- **不做**:Xcelium 商業題;LLM-judge 權重題(BLEU/ROUGE 機械可算,但評分口徑與
  官方不一致 → 不收理解題,只收功能可判題);私有題/reference 永不進 repo。
- **pass@k 與取樣**:harness 對同一 solution 的評分是確定的;多重取樣屬 agent 端
  eval loop(叫 N 次 agent、各存一個 run 目錄),harness 只負責逐 run 判 PASS/FAIL
  與 `report` 聚合 — 口徑寫進 agentbench README,避免「harness 內做取樣」的污染。

**轉錄管線落地紀錄(2026-12-13 深夜;§6 序 3/5 完成)**:
- 產生器 = `tools/make_cvdp_taskpack.sh`(skip-existing 抓 v1.1.0 jsonl →
  `vendor/src/cvdp-fixture/` 快取(audit 對 `*-fixture` 免 MANIFEST)→
  **決定性選題**(桶內按 id 排序取前 N)→ 轉錄 committed taskpack;每題
  `NOTICE.md` 帶 CC BY 4.0 / Apache-2.0 歸因)。
- **AB2 全量 = 209 題**(2026-12-13;`PER_BUCKET=999`;8 桶:cid002 42/32、
  cid003 37/31、cid004 23/18、cid016 15/11;pack 1016 檔 5.4MB)。**93 題拒收
  全數歸類**:無 TB 23、cid007 synth/lint 37(另立 verifier 再收)、
  計算型參數 21(例:`M=ceil(log2(N))`、`CODE_WIDTH=DATA_WIDTH+code_width` —
  萃取契約只收整數面)、官方不可重現組態 11(例:MSHR `random.randint` 設定
  的 parametrize 清單 — 官方自身逐 run 變)、缺依賴 1(huffman:依賴檔是官方
  image 私料)。種子 16 題中 penc_0013(計算參數)與 MSHR_0001(不可重現)
  被新過濾正確改判 — 舊種子這兩題其實是靜默壞題(參數面沒轉進去)。
- **評測契約 v2**(對齊官方 test_runner.py 逐形):`params`(靜態 build
  parameters,預設值來源 = 函式簽名/getenv 預設/parametrize 單值/plain 常數
  指派/bool;註解行不進萃取面)、`param_sweep`(多組態題:parametrize 多值 /
  for VAR in […] / zip 平行清單 / var→key 轉位;verifier 逐值 build+test 計總)、
  `plusargs`(TB 吃 cocotb.plusargs 時 seed 固定 sweep ×10)、`srcs`(多檔案題
  的 context 依賴,verifier 以 AB_SRCS 一併編譯)、params 同名 env +
  `PARAM_` 前綴 env 匯出(TB 讀 `os.getenv("WIDTH")` 的官方形態)、timescale
  1ns/1ps(官方慣例;ps 精度超集)。
- **verifier = `tools/agentbench/verifiers/cocotb2.sh`**(cocotb 2.0.1 variant ×
  icarus runner;results.xml 機判;全 sweep tests>0 且 failures=errors=0)。
  兩支鑑別筆記進 verifier 檔頭註解:runner 會以 driver 的 `sys.path` **覆寫**
  sim 子程序 PYTHONPATH(TB 目錄必須先進 sys.path);**cocotb 2.0 的 XUnit
  不寫 testsuite 屬性**(1.9 有 tests/failures/errors)→ 判準 = 數 `<testcase>`
  與 `<failure>/<error>` 子元素。
- **管線驗證(三條 verifier 路徑全綠)**:penc_0001(plusargs sweep)good→PASS /
  bad→FAIL / 兩次 run 零差(result.json 僅 wall/ts 異);16qam_0001(自含 TB +
  `params: N=4`)→ PASS(100 測例 0.21s);scrambler_0001(`param_sweep`
  兩輪 build)bad 解 → `FAIL tests=2 failures=2` = sweep 機械面(逐值 build、
  計總)驗證;**CLA_0005 手解 PASS(100 測例)** = context 修復流正向控制
  (bug 集:FF23/24↔FF25/26 管線操作數對調、FF31/32 結果組裝對調、
  `carry1=C[WIDTH]`、done 鏈吃 `start`、CLA 內 C 鏈組合化 — 原設計 C 鏈
  逐位暫存 = 1 bit/cycle 漣漪,100% 吞吐下逐輸入必錯)。
  (2026-12-14 更正:種子期的 `params: N=4` 在 2026-12-13 全量重生後實為 `N=2` —
  萃取器截斷 bug 的症狀,見下方 SL2 紀錄 R5;SL2 後為 `param_sweep: "N=2 N=4"`。)

**SL2 轉錄時自檢落地紀錄(2026-12-14;[self-improve-plan-v1.md](self-improve-plan-v1.md) §4)— pack 209 → 208**:

- **產生器內建自檢**(`tools/make_cvdp_taskpack.sh`,檔頭 S0–S5 / D1–D2)。S0 萃取器
  單元自檢**恆開**(34 個合成 runner 樣本 = F1 各形 + 本輪新增形;突變測試把 7 種
  舊 bug / 退化植回,7/7 被攔 — 不過即中止,產出不可信)。S1–S5 靜態契約檢查恆開。
  `SELFTEST=1` 開動態自檢(需 stage python + cocotb2 variant + iverilog):D1 = TB
  於 variant 環境動態 import(暖機後;`ModuleNotFoundError` → `tb_import`),D2 =
  stub 煙囪 — 以**分數檔同一個 stub-copy agent** 跑 cocotb2 verifier,class 由 ab.py
  判:`harness-error` → 拒收;`compile-error` 只放行「stub 本質不可編譯」兩形
  (`top-rename` = 題目要求改名/新增 top;`param-introduce` = 題目要求引入參數 —
  編譯錯誤僅此一形才放行;SL3-B 增第三形 `lint-hard-error` = cid007 lint 併
  cocotb2 題的起點設計在 iverilog 即硬錯(async_filo_0025 / binary_to_gray_0013 /
  elastic_buffer_0005 / one_hot_address_0001),另增 D3 face 隔離煙囪 — ab.py 首
  FAIL 即停,sim 不過的題 face verifier 輪不到 → stub 必須單獨把 face verifier
  跑到判決且不得出 `HARNESS` 行);其餘 class = sim 有跑。自檢失敗 = 該題拒收並
  計入統計,不中止產生器。`SELFTEST_ONLY=<regex>` 限題、`SELFTEST_BUDGET`
  (預設 30s)、`CVDP_PACK_DIR` 輸出覆寫(決定性對拍用)。pack 目錄 = 產生器
  輸出的唯一真相:逐題原子替換 + 未取題目目錄清除。
- **SL0 的 13 題判定**(1 harness-error + 12 compile-error;「本質」= stub 的結構性
  失敗,轉錄忠實,非壞題):

  | 題 | 根因 | 處置(產生器)| stub class 修前 → 修後 |
  |---|---|---|---|
  | fsm_seq_detector_0023 | TB `import test_runner`(R1)| package shim | harness-error → **tb-fail**(`FAIL tests=6 failures=4`)|
  | barrel_shifter_0037 / binary_to_BCD_0010 / gcd_0009 / gcd_0015 / gf_multiplier_0013 / run_length_0007 / word_reducer_0008 | 上游「改名/新增 top」題:prompt 明定新 module 名,`.env TOPLEVEL` 同名,起點檔 root module 是舊名 → stub 逐字複製必 `Unable to find the root module`(本質 top-rename)| 煙囪放行(top-rename);其中 5 題另補回被丟的 sweep(R3)| compile-error → compile-error |
  | cdc_pulse_synchronizer_0013 / cont_adder_0006 / cont_adder_0023 / digital_dice_roller_0004 | prompt 要求引入參數,起點檔無該 parameter → `-P` 必 `parameter not found`(本質 param-introduce)| 煙囪放行(param-introduce);參數面修正:cdc `NUM_CHANNELS` 4 → 8(R3 空白形)、cont_adder_0006 1 → 24 組態、digital_dice 1 → 4 組態、cont_adder_0023 的 ACCUM_MODE sweep 坍縮(R7)| compile-error → compile-error |
  | ping_pong_buffer_0001 | 固定依賴同時在 `public/src/` 與 `srcs`(R9)| 依賴改放 `public/deps/` | compile-error → **validity**(無起點檔可複製)|

- **自檢抓出的根因(原 209 題內;SL0 的 class 分布只看得到 R1 的 1 題)**:

  | # | 根因 | 影響 | 處置 |
  |---|---|---|---|
  | R1 | TB `import test_runner`(CVDP pytest 包裝,不複製)。上游 `test_runner.py` 原文放進 private/tb 反而無效:verifier 的 `test_*.py` glob 把它當 test module,模組層 `os.getenv("VERILOG_SOURCES").split()` 即炸(實測仍 `FAIL tests=0`) | 2(fsm_seq_detector_0001 / 0023;0001 無起點檔,stub 下是 validity,SL0 看不到)| 僅「未使用成員的 import」以 package shim 滿足;有成員使用 → `tb_needs_runner` |
  | R2 | 官方 `.env MODULE` ≠ harness 的 test_*.py 全集:上游多帶的 test 檔被 verifier 一併執行 | 1(generic_nbit_counter_0036 的 `test_ring.py`)| 模組面 = MODULE;MODULE 外的 test 檔不複製 |
  | R3 | 萃取器的 list-literal parametrize **從未生效**(`_lits` 未去方括號 → `[4,6,8]` 切成 `['[4','6','8]']` → 非整數 → 靜默無 sweep);多 decorator 只看第一個;`parametrize (` 空白形不匹配 | 40 題的官方 sweep 面沒轉進去(其中 7 題以函式簽名預設 0 建 build:nbit_swizzling ×3、prbs_gen_0003、restoring_division_0001、rs_232_0001、run_length_0001)+ **6 題被誤拒** bad_params | 去括號 + 逐 decorator 一維度取笛卡兒積;38 題補回 sweep(2 題轉 R4 拒收)、6 題解鎖 |
  | R4 | 行內隨機清單在非首個 decorator 漏判(舊碼只看首 decorator)→ 取函式簽名預設 | 2(axi_tap_0001 / 0009:`ADDR_WIDTH=0 DATA_WIDTH=0` 退化組態)| `ambig_sweep` 拒收(規則 3 一致化)|
  | R5 | `[a] + [b] + [random…]`(上游「最小值 + 預設值 + 隨機」慣用)被 regex 截成首段 → 只測最小值 | 13 題(7 題前綴 ≥ 2 值 → 升為 sweep)| 取決定性前綴;隨機尾段 = 已記差異(`nondet_tail`)|
  | R6 | 規則 5 白名單把 runner 的 `os.environ[X] = …` 當「可匯出」,但 cocotb2 driver 不匯出 → TB 無預設讀取必炸 | 2(fsm_seq_detector_0001、manchester_enc_0005:永遠不可過;後者 class 是 `tb-fail` — TB 自身的 TypeError 也計入 failures)| 白名單只認 driver 真的匯出的面 → `tb_env_gap` 拒收 |
  | R7 | cocotb2 driver 在 sweep 路徑**不匯出 sweep 鍵的 env**(實測;`run_once` 的 `export_env(None)` 只帶靜態 params)→ TB 讀 `PARAM_<sweep 鍵>` 會回落自己的預設值,與 build 值錯位 | 1(cont_adder_0023 `PARAM_ACCUM_MODE`)| 該維度坍縮為 TB 預設值(單一組態);無預設 → `sweep_env_gap` |
  | R8 | plusargs 面:TB 讀 3 個 plusargs(官方逐組態傳矩陣資料),verifier 只支援單一 plusarg sweep 且與 param_sweep 互斥 → 必 KeyError | 3(matrix_multiplier_0001 / 0007 / 0010:永遠不可過)| `plusargs_gap` 拒收 |
  | R9 | 固定依賴同時在 `public/src/` 與 `srcs` → stub 複製後同檔編譯兩次 | 1(ping_pong_buffer_0001)| 依賴改放 `public/deps/` |

- **拒收歸類新帳(302 → 取 208 / 拒 94)**:無 TB 23、cid007 synth/lint 37、官方不可
  重現/契約外 17(11 + 4 自 bad_params 移入 + 2 新)、參數不可解 11(21 − 6 解鎖 − 4
  移出)、缺依賴 1、runner 私傳 env 2、plusargs 面 3。對拍舊判定(302 題逐題):舊拒
  → 新取 6(R3 誤拒);舊取 → 新拒 7(axi_tap_0001 / 0009、fsm_seq_detector_0001、
  manchester_enc_0005、matrix_multiplier_0001 / 0007 / 0010);舊拒內主歸類搬動 4
  (modified_booth_mul_0002 / prim_max_0001 / square_root_0003 / word_reducer_0001:
  bad_params → ambig_sweep)。
- **參數面變更 47 題(task.yaml;verdict 不變)**:sweep 補回 35、決定性前綴升 sweep 7、
  TB 讀 sweep 鍵而坍縮 1、單值修正 1(cdc `NUM_CHANNELS` 4 → 8)、deps 改路徑 1、
  檔案面 2(shim / MODULE 外 test 檔)。帶起點檔的 26 題 stub before → after 對帳:
  overall 0 變;class 僅 fsm_seq_detector_0023(harness-error → tb-fail)與
  ping_pong_buffer_0001(compile-error → validity)。
- **成本實測(2026-12-14 darwin;61 題 = 47 變更 + 6 解鎖 + 5 抽樣 + 13 判定題)**:
  SELFTEST 42.4s — 無起點檔 0.054s/題、帶起點檔均值 0.41s(中位 0.25s、最大 2.1s)、
  掛死題 = 預算上限 30s;外推全 208 題 ≈ 64s。D1 單獨對全 208 題探測 17s、208 OK。
- **已記差異(SL2 起)**:R5 隨機尾段不入面;R7 的維度縮為單一組態;plusargs 隨機
  向量改固定 seed(既有)。
- **待決(verifier 端;產生器不得越界,改了要回頭放寬對應的 S 規則)**:①
  `cocotb2.sh` 的 `run_once` 讓 `export_env` 帶當輪 build_params → sweep 鍵 env 可
  匯出(解鎖 R7 坍縮);② 多 plusargs + 逐組態資料向量(解鎖 matrix_multiplier ×3、
  manchester 的 `TEST_SEQUENCE`);③ 資料向量 decorator 內的整數參數(manchester
  `N ∈ {6, 8, 31, 29}`)。

## 5. 分數重現與 baseline(AB2 驗收)

- 兩次 run 零差 = 重現;差異逐筆歸類(工具能力/題目側/包裝)。
- baseline 分數檔(逐題 PASS/FAIL + 題數 + toolchain sha)落 `docs/`,與
  regression baseline 同規則:改動後重跑對照,PASS→FAIL 一律視為迴歸。

**AB2 驗收(2026-12-13 完成)**:stub-copy agent 兩次全量 run(209×2)→
**209/209 逐題判定完全一致**(result.json 僅 ts/wall 異);分數檔 =
[agentbench-cvdp-baseline.md](agentbench-cvdp-baseline.md)(逐題表 + 正向控制
+ 重現動線)。正向控制 = penc good PASS / bad FAIL、16qam PASS、CLA_0005 手解
PASS、scrambler sweep 機械面 — 同一 verifier 的 PASS/FAIL/timeout 三態都實證。

## 6. 執行順序

| 序 | 事 | 產出 |
|---|---|---|
| 1 | E4a:vendor cocotb 2.0.1 + pytest 8.3.2(+依賴盤點)→ variant side-install | stage 可切換兩版本 |
| 2 | ~~E4b:既有 fixtures × 兩版本鑑別~~ ✅ 2026-12-13:counter + SERV 兩真 fixture × 2.0.1 全綠,差異清單 7 筆逐筆歸類(§3)| 差異清單 + pin 決策輸入 |
| 3 | ~~轉錄樣本~~ ✅ 2026-12-13:16 題分層樣本(§4 落地紀錄)+ cocotb2 verifier + good/bad 管線驗證綠 | taskpack/cvdp/ 16 題(AB2 種子)|
| 4 | ~~E4 消解決策(pin 升級 vs harness 層留用)~~ ✅ 2026-12-13 定案:CVDP 評測面走 variant(cocotb2 verifier),core pin 1.9.2 不動 — 紀錄 = §3(執行驗證:E4b fixtures + AB2 種子控制組)| 決策紀錄 = 本檔 §3 |
| 5 | ~~全量轉錄 + 兩次 run 零差 + baseline 分數檔~~ ✅ 2026-12-13:209 題(stub-copy 兩次 run 209/209 零差;分數檔 = docs/agentbench-cvdp-baseline.md)| AB2 驗收達成 |
| 6 | (後段)heavy agentic 集(git bundle、docker 內動檔) | 另立計畫 |

## 7. v1 已知不足(給 v2;2026-12-13 實查後更新)

已解消(§2.1 / §3 鑑別 / E4a / AB2 全量):HF dataset 格式 ✅、cocotb 2 API 面
(`unit=`)✅、pytest 依賴樹 ✅、nonagentic 面可機判比例(100%)✅、cocotb 2.0.1 ×
iverilog VPI(counter + SERV 全綠)✅、**CVDP TB 其餘 2.0-only 面**(`unit=`
之外:random seeding 契約、results.xml 解析細節、XUnit 無 testsuite 屬性)✅ —
AB2 種子控制組 + 全量 209 題逐題於 2.0.1 執行(2026-12-13)。

仍未查:

- agentic / agentic_heavy 面的交付形(git bundle 真 repo)與轉錄管線適配。
- LICENSE 的 NOTICE 逐組件歸因細節(轉錄題的歸因行 = 產生器職責,已寫進
  taskpack NOTICE.md;上游 NOTICE 全文快取待逐組件對照)。
- commercial 面(302 對應的 Xcelium 題)與 no_commercial 的題數對應關係
  (783 = 全 config 合計?未逐檔清點)。
- cid007(37 題帶 TB 的 synth/lint 題型)與 21 題計算型參數題的 verifier
  擴充(synth/lint verifier、安全算式萃取)。
- 磁碟:主碟剩 ~43GB;HF 快取(v1.1.0 六 jsonl ≈ 20MB)與 vendor 樹空間預算未列。
