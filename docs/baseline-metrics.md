# 五構面 Baseline 彙總帳本(自我改進迴圈度量頁)

> 2026-12-14 初建(Iter 0 基線快照)。上位計畫:[self-improve-plan-v1.md](self-improve-plan-v1.md) §4b / §5。
>
> **單一真相源分工(不重複抄錄明細、不生文件碎片)**:
> - 原始明細續留既有權威檔:`docs/regression-baseline-<os>-<arch>.md`(regression 66 suite,由 `tools/regression.sh` 自動重產)、`docs/agentbench-cvdp-baseline.md`(CVDP 209 題逐題表與 class 分布)、`docs/pitfalls.md`(坑索引)。
> - 本檔只存**五構面跨迭代聚合對照(baseline → 迭代新值)**與 SL4 A/B diff 摘要;每次迭代 commit 隨附本檔 diff 作為機判證明。未有實測現值者一律標「**待測**」並附量測指令/量測點,絕不猜填。

## 0. 五構面總覽(Iter 0 基線 vs 最新迭代)

| 構面 | 核心機判指標 | Iter 0 基線現值 | 最新迭代 | 改進 / 退化判準 |
|---|---|---|---|---|
| **① 建置更快** | `tools/build.sh` 冷/暖 wall time(s)+ 逐組件耗時 | 冷/暖全量 **待測**(ccache 暖迭代槓桿已證 23×:`yosys` 229s→10s,全測判準不開) | 兩平台首測(2026-12-14):darwin 冷 **2121s**/暖 **1820s**;linux 冷 **1648s**/暖 **1967s**(NPROC=9 受限;−j18 撞 VM OOM)— 兩平台皆無跳過閘,暖迭代無實質節省;詳 §1 | 冷建或暖迭代 wall 降且三件套全綠 = 改進;無故變慢 = 退化調查 |
| **② 品質更穩** | verify 閘數(0-FAIL/0-SKIP)、兩平台 regression 0-FAIL、兩次 run 零差 | darwin verify **89/0/0**(兩輪)、reg **64/0/2**;linux(A6)verify **77/0/0**、reg **66/0/0**(89-gate 樹待測);CVDP **209/209 零差** | SL3(`65c483a81`):verify **95/0/0 兩平台**(93→95);CVDP **268/268 兩輪零差**;regression 未重跑(本輪不觸工具鏈;上值 66/0/0);2026-12-15 pack+AB5 輪:verify 95→**96**(`agentbench check` gate,darwin 重跑 @ HEAD);2026-12-16 agent-in-loop 輪:verify **96/0/0 兩平台**(selftest 五→十斷言,閘數不變;`6d7b6bda4`)+ audit PASS;**harness 變更 A/B 零差**(stub 面 268/268、agent 面 63/63;§6);2026-12-17 工具迴圈輪:verify **96/0/0 兩平台**(selftest 十→**十二斷言**,閘數不變;代碼 `8c7ba91ba`)+ audit PASS;SL4 A/B 零差(stub 面 275/275、agent 面 63/63;§6);2026-12-17 Benchmark 擴充輪:verify **100/0/0 兩平台**;ADB 計分面補完輪(vendor fftw + 平台閘,`cfdcba8da`):verify **102/0/0 兩平台**、regression 兩平台零差(darwin 64/0/2、linux 容器 66/0/0)+ audit 兩平台 PASS(§2) | 閘數單調不減、兩平台 0-FAIL、兩次 run 零差;任一 PASS→FAIL = 迴歸 |
| **③ 錯誤更少** | `result.json` §2 5 桶 `class` 分布(`harness-error` 優先歸零)+ `pitfalls.md` 迭代新增/復發數 | `class` 分布 **待測**(SL0 未落地;現僅 gate 粗分:validity 142 / tb 66 / timeout 1);pitfalls 累計 **129 列**(harness/klayout 節 8 列) | SL3(`65c483a81`):validity **157** / compile-error **17** / tb-fail **93** / timeout **1** / harness-error **0**(詳 §3.1;舊 208 題桶與 SL2 基線完全一致);pitfalls 累計 **143 列**(harness 節 12;+1 = 2026-12-15 verify gate pipe 競速假綠,現 **144** 列/harness 節 13);2026-12-16 +8(新節「LLM 子代理派工」)= **152** 列;舊坑復發 **1**(長跑中編輯腳本;§3.2);2026-12-17 +5(harness 節 +3、LLM 派工節 +2)= **157** 列;舊坑復發累計 **2**(本輪 +1:verify 執行中改 ab.py;§3.2);2026-12-17 Benchmark 擴充輪 +18 = **175** 列、舊坑復發累計 **3**(第 3 次:fixcheck tmux 進行中改 verifier);ADB 計分面補完輪 +4 = **179** 列、舊坑復發 +0(累計 3;§3.2);**SDL0(v2,2026-12-22)**:pitfalls **260** 列、有閘 / 工具列 **53(20%)**;lessons 帳本 **48 列 = landed 40 / open 0 / debt 8**(§3.3);舊坑復發 **+2**(累計 5:#291 bash 3.2 多位元組變數名、#214 `| head` SIGPIPE — 兩者本輪都升級為閘);**SDL1(2026-12-22)**:pitfalls **262** 列、有閘 / 工具列 **55(21%)**;lessons **52 列 = landed 43 / open 0 / debt 9**;舊坑復發 +0| `harness-error` 單調降至 0(`>0` 禁宣稱能力分數);舊坑復發 = 退化(目標 0);lessons `open` = 0 |
| **④ 流程更順** | SL1 chaos 閘覆蓋數(0→4)+ 孤兒進程/長跑打斷事故數/迭代 | chaos 閘 **0/4**(既有 verify 另含 3 筆拒收對拍);F3 孤兒歷史 1 次 → 第一圈實證 `gcd_0023 × 8s` **0 殘留**;事故計數自 SL0 起記 | **SL1(`050d4b870`):chaos 閘 **4/4** 進 verify(89→93,chaos 段實測 **5–6s** < 60s);掛死收屍零殘留、三形 config 越界拒收、stub 無副產物物理零啟動、`ab.py \| head` 斷管守護(detail log 220 行全量落盤)| chaos 閘 4/4 進 verify;F3 類孤兒與長跑打斷復發率 = **0** |
| **⑤ Agent 解題** | AB2(208/解鎖後)+ AB3(1)+ AB4(2)之 PASS 數(stub 下限 → agent 分數)+ 失敗 class 分布 | stub:AB2 **0/208**(SL2 後 208 題,兩輪零差)、AB3 **0/1**(兩次 run 零差 ✅)、AB4 **0/2**(兩次 run 零差 ✅);正向控制:CVDP 3 PASS、AB3 3/3、AB4 mux 5/5 & ahuja 8/8;agent **待測**(SL5) | SL3(`65c483a81`):測量面 208→**268**(解鎖 60);stub AB2 **0/268**(兩輪零差,五桶 harness-error = 0);**SL5 前置探針(2026-12-16,GLM-5.4 單發 60 分層樣本):CVDP 60 題 **35/60(58.3%)**+ AB3 **1/1**(CLOSE 3/3)+ AB4 **0/2**;失敗 class = tb-fail 22 主導(詳 [agentbench-glm54-probe.md](agentbench-glm54-probe.md) §7);**回饋重試(2026-12-16;feedback-1 / assert / 1 輪,同 26 個 FAIL 題各派 1 次):63 題面 37 → 48 / 63(76.2%;45 分預算內 45 / 63)→ 第二輪 5 題 → 49 / 63(77.8%)**;`harness-error=0`、多寫入者互撞 0(詳探針報告 §8);**工具迴圈(2026-12-17;toolloop-1,同 14 個 FAIL 題各派 1 次、selfcheck 上限 20):0 / 14 → 63 題面維持 49 / 63**(五桶 49/13/1/0/0;瓶頸 = 每步思考量,探針報告 §9)| `harness-error = 0` 且兩次 run 零差前提下,PASS 數高於 stub 基線且逐迭代上升 |

---

## 1. 構面 ①:Toolchain Build Faster(建置更快)

> 規則:全量離線驗收判準(`tools/baseline.sh` / `tools/test-linux-docker.sh`)**一律不開 ccache**;ccache 只作開發暖迭代加速槓桿,冷/暖指標分欄記錄、不得混比。
> 計時點:`builder/common.sh` `run_component` 完成行印 `<name> 完成 (Ns)`(ce0bbbc62);「暖重跑」= 同 stage 樹再跑 `tools/build.sh`(組件腳本重跑,靠 make/configure 增量)。冷建量測指令:`rm -rf _builds _libs output/stage && time tools/build.sh`。
> **2026-12-14 darwin 首測發現:現行 builder 無「組件已完成即跳過」閘 — 暖重跑只省 14%,xls/toolchain/cmake/openroad 的 configure+make 幾乎全量重做。任何跳過閘 / ccache-darwin 落地,以 1820s 為改進前對照點。**

| 迭代 / git | 平台 / 硬體 / NPROC | 全量冷建 wall(s) | 暖重跑 wall(s) | Top 慢組件(耗時,冷) | 備註 / 驗證 |
|---|---|---|---|---|---|
| run1(`b26bd842d`,修復前) | darwin-arm64(native,M5 Max,18) | **2114s(35:14)@ 53/58 組件 — 失敗點**:`magic` 8s 炸 `LDFLAGS_MAKE_ARGS[@]: unbound variable`(bash 3.2 + set -u 空陣列;冷路徑首測現形)→ `555ded056` 修 | — | xls 262 / openroad 200 / cmake 182 / toolchain 181 | 原始 log:`output/coldbuild-run1-20261214.log` |
| **run2 = 正式基線**(`555ded056`) | darwin-arm64(native,M5 Max,18) | **2121s(35:21),58/58 全綠**(user 10279s,CPU 550%;逐組件 sum 2120s) | **1820s**(僅 −14%;sum 1812s;僅 2 組件 0s) | **xls 211 / toolchain 194 / cmake 188 / openroad 152 / z3 131 / boost 123 / yosys 106 / python 89 / ortools 85 / ngspice 72** | pypkgs 事後補平鋪修(cocotb egg → 見 §3.2 坑);新樹 verify **89/0/0** + regression **64/0/2 零差** + audit PASS |
| linux-arm64(docker 斷網;u22gcc13 標準環境,ad-hoc 冷 volume) | **1648s**(sum,58/58 全綠 @ `39ea17a6f`;全鏈 build→verify→regression→audit EXIT=0,鏈總 57:35) | **1967s**(32:47;NPROC=9 受限:標準 `-j18` 撞 OrbStack VM **15.66GiB** OOM `cc1plus Killed` — 滿併發暖重跑無法完成,**暖 > 冷** 為併發折半所致;無跳過閘 = 溢出即全量重編的第二重痛點)| **xls 306 / openroad 239 / yosys 146 / z3 136 / pypkgs 81 / nextpnr-ecp5 76 / ortools 75 / cmake 66 / verilator 51** | 首輪冷建踩 pypkgs pipefail 無聲死(82s,`39ea17a6f` 修);修後乾淨重測。容器內 verify **93/0/0** + regression **66/0/0** + audit PASS |
| **ADB 計分面補完輪**(`cfdcba8da`,u22gcc13 標準 volume,全量乾淨建置 **59 組件**〔+fftw〕) | linux-arm64(docker 斷網;OrbStack VM,`BUILD_NPROC=9`) | **2700s**(逐組件 sum,45:00),59/59 全綠 | — | **xls 552 / openroad 459 / yosys 263 / z3 233 / ortools 141 / cmake 114**;fftw 12s / ngspice 47s(含 FFTW 連結檢查) | 全鏈 build→verify→regression→audit EXIT=0(§2 同輪列);標準 `-j18` 有 OrbStack VM OOM 已知坑,本輪直接帶 9(首次啟動 2 分鐘內發現沒帶、重開,未採計)|
| *(已證明加速槓桿 — 非全測基線)* | linux docker volume 樹(開 ccache) | — | `yosys` **229s → 10s**(23×,命中率 95–97%) | — | 任務書前期實測事實;全測判準不開 ccache,僅證暖迭代提速可行性 |

---

## 2. 構面 ②:Quality More Stable(品質更穩)

| 迭代 / git | 平台 | verify(pass/fail/skip) | regression(PASS/FAIL/SKIP,總耗時) | audit-offline | benchmark 兩次 run 零差 | 原始出處 |
|---|---|---|---|---|---|---|
| Iter 0(`7d94963bb`–`eebd442f6`) | darwin-arm64 | **89 / 0 / 0**(兩輪實測綠,含 klayout CLI) | **64 / 0 / 2**(1666s @ `7d94963bb`) | **PASS** | CVDP 兩輪零差(SL2 後 **208 題**,sweep1≡sweep2 ✅);AB3/AB4 stub 兩次 run 零差 ✅ | `docs/agent-ic-baseline.md:54-55`、`docs/regression-baseline-darwin-arm64.md`、`docs/agentbench-cvdp-baseline.md:7-8` |
| Iter 0(`0f27cf090`,A6 樹) | linux-arm64(docker 斷網) | **77 / 0 / 0**(A6 樹) | **66 / 0 / 0**(2667s @ `0f27cf090`;doc 已於 12-14 隨 `4477af538` 重產:`6124f42b8` 同 **66/0/0** 判準零差,2216s 速度僅相對對照) | **PASS** | **待測**(下輪 `tools/baseline.sh linux`) | `docs/agent-ic-baseline.md:56-57`、`docs/regression-baseline-linux-arm64.md` |
| **SL1 樹首測**(`39ea17a6f`,u22gcc13 標準環境,**冷建** ad-hoc volume) | linux-arm64(docker 斷網) | **93 / 0 / 0**(現行 93-gate 樹;**93 兩平台成立**) | **66 / 0 / 0**(1590s @ `39ea17a6f`,判準零差) | **PASS** | **待測** | 冷建全鏈實測:`BASELINE_LINUX_VOLUME=eda-linux-measure-cold tools/baseline.sh linux`(build→verify→regression→audit EXIT=0,鏈總 57:35) |
| **SL3 樹**(`65c483a81`,u22gcc13 標準樹暖用) | 兩平台 | darwin **95 / 0 / 0** + linux 容器 **95 / 0 / 0**(93→95:+cid007-synth/cid007-lint demo 對拍閘;**95 兩平台成立**) | **未重跑**(本輪變更面 = CVDP 產生器/verifier/verify 閘,不觸工具鏈與 regression suites;上輪實測 66/0/0 @ SL1 樹,SL4 A/B 協議或下輪全測補) | **未重跑**(本輪無新網路抓取路徑;上游未動) | CVDP **268/268 兩輪零差** ✅(`_builds/sl3-full/`) | darwin:`tools/verify.sh` 全量;linux:`WORKDIR=volume:eda-linux-u22gcc13 PHASES=verify tools/test-linux-docker.sh`(git archive 同步;`_builds/sl3-linux-verify.log`)|
| **工具迴圈輪**(`8c7ba91ba`,u22gcc13 標準樹暖用) | 兩平台 | darwin **96 / 0 / 0** + linux 容器 **96 / 0 / 0**(selftest 十二斷言;**96 兩平台成立**) | **未重跑**(本輪變更面 = agentbench harness,不觸工具鏈與 regression suites) | **兩平台 PASS**(darwin + 容器內) | agent 面 63/63 零差(49 題新舊碼對照 + 14 題收案帳對帳);stub 面 275/275 零差 | darwin:`tools/verify.sh` + `tools/audit-offline.sh`(tmux;`_builds/tl-verify-darwin.log`、`_builds/tl-audit-darwin.log`);linux:`PHASES='verify audit' WORKDIR=volume:eda-linux-u22gcc13 tools/test-linux-docker.sh`(`_builds/tl-linux.log`)|
| **ADB 計分面補完輪**(`cfdcba8da`,vendor fftw + ngspice `--with-fftw3` + harness 平台閘;u22gcc13 標準樹,**全量乾淨建置** `BUILD_NPROC=9`) | 兩平台 | darwin **102 / 0 / 0** + linux 容器 **102 / 0 / 0**(100→102:+「ngspice fft 走 FFTW」對拍、+「task.yaml 平台閘」;**102 兩平台成立**) | darwin **64 / 0 / 2**(1787s)+ linux 容器 **66 / 0 / 0**(1947s);**兩平台 baseline diff 皆零差**(無 suite 集合 / 狀態變化)| **兩平台 PASS**(darwin `baseline.sh local` 首段;容器內 audit 四段之一) | ADB 雙向自檢兩平台全量重掃(ngspice binary 已換 → 舊結果作廢;見 §6 本輪列);既有面 taskpack 檔零變更(CVDP 268 / VeriScope 501 / RTLLM 40) | darwin:`tools/baseline.sh local`(`_builds/baseline-local-cfdcba8da.log`);linux:`BUILD_NPROC=9 tools/baseline.sh linux`(`_builds/baseline-linux-cfdcba8da.log`) |
+| **SDL0 進料帳本輪**(`14dce92f7`,v2 第一圈;不動工具鏈 / verify.sh)| 兩平台 | darwin **130 / 0 / 0**(`verify-sdl0`;+0 閘 — 帳本閘落 audit 不落 verify)| **未重跑**(本輪不觸工具鏈與 regression suites;上值 66/0/0)| **兩平台 PASS**:darwin **35 PASS**(34 → 35:+教訓帳本契約;負控 open 1 列 → EXIT=1)· linux 容器 **32 PASS**(`linux-audit-sdl0`,PHASES=audit 經正規驅動;lesson-lint selftest 12/12 在 mawk + bash 5 下全綠)| 帳本 `docs/lessons.tsv` 48 列兩次 lint 零差(darwin / linux 同統計行)| `_builds/verify-sdl0-*.log`、`_builds/audit-sdl0-final2-*.log`、`_builds/linux-audit-sdl0-*.log` |
+| **SDL1 proven 層輪**(本輪 `loop: SDL1`;不動工具鏈 / verify.sh)| 兩平台 | **proven 兩平台**:darwin **31 checks / 28 ok / 0 unexpected / 3 notrun**(1m46s)· linux 容器 **31 / 27 ok / 0 unexpected / 1 skip(dispatch:容器無 bun)/ 3 notrun**(1m31s 含 volume 同步);smoke 沿 130 / 0 / 0(verify.sh 未動;`baseline.sh local` 全階梯見 §6 本輪列)| `baseline.sh local`(含 [0/3] proven → audit → verify → regression → doc 重生 + suite diff)| 兩平台 PASS(audit 未變)| 負控 ×2:`proven --selftest`(demo good→bad → rc 1)· 階梯(L1 紅 → `local` exit 4 不跑下層)| `_builds/proven-*.tsv`、`_builds/linux-proven-sdl1-*.log`、`_builds/baseline-local-sdl1-*.log` |

---

## 3. 構面 ③:Less Error(錯誤更少)

### 3.1 失敗分類學 5 桶分布(CVDP;SL0 209 題 → SL2 208 題 → SL3 268 題)

> `tools/agentbench/ab.py` 已於 SL0 落地 `class` 與 `metrics[].class` 欄位(判準見 `docs/self-improve-plan-v1.md` §2);`report` 對舊 artifacts 現場重判且不回寫既有 `result.json`。下表為 sweep1 實測值(與 `docs/agentbench-cvdp-baseline.md` gate 粗分 142 / 66 / 1 完全對帳)。

| 迭代 / git | agent / 題數 | `validity` | `compile-error` | `tb-fail` | `timeout` | `harness-error` | 備註 / 出處 |
|---|---|---|---|---|---|---|---|
| SL0(`bd7541750`) | `stub-copy`(209) | **142** | **12** | **53** | **1**(`gcd_0023`) | **1**(`fsm_seq_detector_0023`) | — |
| SL2(`050d4b870`+`39ea17a6f` 產生器) | `stub-copy`(208) | **144** | **11** | **52** | **1**(`gcd_0023`) | **0** ✅ | harness-error 歸零(`fsm_seq_detector_0023` TB shim 修);209→208(拒 7 解鎖 6);交集 202 題 overall 零差;sweep1≡sweep2 | sweep2 對照 209/209 完全一致(零差);與 gate 粗分 142/66/1 完全對帳(12+53+1=66);量測:`output/stage/bin/python3 tools/agentbench/ab.py report --results _builds/ab2-full/sweep1`;明細見 `docs/agentbench-cvdp-baseline.md` |
| SL3(`e07e854d4`+`65c483a81`) | `stub-copy`(268) | **157** | **17** | **93** | **1**(`gcd_0023`) | **0** ✅ | SL3-A 解鎖 20(評估器 13V/2C/5T)+ SL3-B face 40(4C/36T);**舊 208 題桶 = SL2 基線完全一致**(144/11/52/1 ✅ 機驗);兩輪 sweep 268/268 零差;量測:`_builds/sl3-full/sweep1`(tmux + stage PATH/LD)|

### 3.2 `docs/pitfalls.md` 坑數流量與舊坑復發追蹤

> 區分原則:**新坑新增列數** = 邊界擴張的正常發現流量;**舊坑復發次數** = 已被記錄卻再次踩中(退化警報,目標 = **0**)。

| 迭代 / 日期 | pitfalls 累計列數 | 本迭代新增列數 | harness/klayout 節列數 | 舊坑復發次數 | 備註 / 出處 |
|---|---|---|---|---|---|
| Iter 0(2026-12-14 快照) | **129** | *(基線盤點,未按迭代拆)* | **8**(含兩輪 agentbench 新增:SIGPIPE 殺監管者、BSD grep `\s`、變數錯位、孤兒收屍等) | **待測** *(自 SL0 起逐迭代計)* | `docs/pitfalls.md`(全檔表列 + 第 203–216 行) |
| SL0/基線① 迭代(2026-12-14) | **135** | **+6**(本線 darwin 2:magic bash 3.2 空陣列冷路徑炸 `555ded056`、cocotb legacy install 落 egg → VPI 鏈斷;同期另一線 linux u22gcc13 標準樹首跑 4,其中 cocotb egg 坑與本線同根因雙記)— **冷路徑首次實測家族:暖樹殘留產物蒙混全數現形** | 8(不變) | **0** | `docs/pitfalls.md`(magic 連環雷節 +1、python 節 +1、linux-docker 節 +4) |
| SL1/基線①-linux 迭代(2026-12-14) | **139** | **+3**(pipefail 反面雷:`ls -d glob*` 無匹配 + `var="$(…\| head -1)"` 賦值 rc=2 無聲死 — pypkgs 82s,`39ea17a6f`;SL1 修 ab.py 的 `BrokenPipeError`/`SIGTERM` 漏收屍;macOS `mktemp -d` 忽略 `TMPDIR` + `PIPESTATUS` 賦值重置;linux 容器 `-j18` 撞 OrbStack VM 15.66GiB OOM(`BUILD_NPROC` passthrough 應對)| 8(不變) | **0** | `docs/pitfalls.md`(magic 連環雷節 +1、harness 節 +2)|
| SL3 解鎖桶迭代(2026-12-14) | **143** | **+4**(評估器三坑:`_rhs` 行尾註解入 eval 炸、sweep 變數簽名預設遮蔽衍生鍵算 0、memo `(運算式,組態)` 鍵合併重複組態逐次抽樣 `e07e854d4`;運營教訓 1:tmux/新 shell sweep 無 stage PATH/LD → cocotb2 大量 harness-error 汙染桶,SL2 首輪 64 題實證)| 8 → **12**(harness 節 +4:上述 4)| **0** | `docs/pitfalls.md`(harness 節 +4)|
| pack + AB5 輪(2026-12-15) | **144** | **+1**(verify gate 的 `var="$(ls … \| head -1)"` 管線競速假綠 — 鐵則 5 家族第三變種,只在負載下輸)| harness 節 12 → **13** | **0** | `docs/pitfalls.md`(harness 節)|
| SL5 探針 + agent-in-loop 迭代(2026-12-16) | **152** | **+8**(新節「LLM 子代理派工」:stall 誤診盲重派、定稿後晚寫判決翻盤、output-token-max 無聲死、verifier 短路的歸因錯置、單發盲寫被算成能力不足;回饋重試實測再 +3 = runner 提示誤讀回饋、`DONE` 早於完成通知、禁工具盲改退步)| harness 節 13(不變);新節 **8** | **1**(「長跑進行中編輯該腳本」舊坑復發 1 次:探針期間改了執行中的 agentbench.sh;該閘尚未啟動、無實害,已記)| `docs/pitfalls.md`(LLM 子代理派工節)|
| 工具迴圈迭代(2026-12-17) | **157** | **+5**(harness 節 +3:相對 `--roots` 讓依賴源失效〔A/B 換呼叫形式才現形〕、`ab.py check` 對 agent 產品結構性誤報、iverilog exit status = 錯誤數;LLM 子代理派工節 +2:工具迴圈瓶頸 = 每步思考量、硬停 agent 用量從 usage DB 補算)。列數 = 三欄資料列扣表頭;節別絕對值舊列口徑不一,以增量為準(LLM 派工節 8 → 10)| harness 節 +3;LLM 派工節 +2 | **1**(「長跑中編輯腳本」舊坑復發第 2 次:verify.sh 執行中改 ab.py;該輪 verify 作廢,對終態 code 重跑 96/0/0 + audit)| `docs/pitfalls.md`(harness 節 +3、LLM 子代理派工節 +2)|
| Benchmark 擴充迭代(ADB 2→46、RTLLM 0→40;2026-12-17) | **175** | **+18**(harness 節:容器型 benchmark 轉錄 9〔容器路徑常量雙重身分 ×3 形態、`os.path.join` 絕對段吃 base、跨行隱式串接、根斜線被吃、單引號段未閉、verifier 例外誤記 tb-fail、rsync exclude 未錨定、zsh 普查誤報、S0 斷言自己寫錯〕;RTLLM timescale 前導 1;正控失敗鑑別 3〔provenance 版本線索 ≠ 因果 → 平台數值差、官方 binary 連 FFTW、一次性容器少 LD_LIBRARY_PATH〕;判定層 regression 1;verify gate 接管少 `/` 1;產物含本機絕對路徑 1)| harness 節 +18 | **1**(「長跑中編輯腳本」舊坑復發第 3 次:fixcheck tmux 進行中改了 verifier;該輪作廢,對終態 verifier 重跑兩平台全量自檢 darwin 46/46 + Linux 46/46)| `docs/pitfalls.md`(harness 節 +18)|
| ADB 計分面補完迭代(vendor fftw + 平台閘;2026-12-17) | **179** | **+4**(harness 節:macOS `nm` 前導底線被誤讀成缺符號、選配偵測靜默退回內建 FFT〔建置綠 ≠ 選配生效〕、FFT 對拍 deck 的 `linearize` / `meas`、`ONLY=` 橫幅印組件表總數誤導;另 2 列既有 ADB 發現列的修法欄改指向落地解法〔平台限定表 / 補組態回收〕,不重複計)| harness 節 +4 | **0** | `docs/pitfalls.md`(harness 節 +4)|
| SDL0 進料帳本迭代(v2 第一圈;2026-12-22) | **260** | **+2**(測試/驗證基礎設施節:BSD awk 把 regex literal 裡的 `#` 當註解起點 → `nonterminated character class`;資料檔被一行未測 awk 就地改寫後清空、且 0 列帳本 lint 綠 → 升級 `--min-rows` E15);另 #291 / #214 補 verified-on + 復發註記(不重複計)| 測試/驗證節 +2 | **2**(「bash 3.2 變數後緊接中文字元」#291:lesson-lint selftest 首跑即炸 → 升級為閘;「`cmd \| head` SIGPIPE 殺監管者」#214:`eda-run.sh … \| head -2` rc=141 → 啟動器 `trap '' PIPE`;兩者帳本 L0046 / L0047)| `docs/pitfalls.md`、`docs/lessons.tsv`(L0044–L0048)|
+| SDL1 proven 層迭代(2026-12-22) | **262** | **+2**(測試/驗證基礎設施節:`source builder/common.sh` 帶入 -e 讓「記紅燈後繼續」的腳本無聲結束;bash 3.2 同一行 `local` 右邊讀不到左邊)| 測試/驗證節 +2 | **0** | `docs/pitfalls.md`、`docs/lessons.tsv`(L0049–L0052)|

### 3.3 知識形態指標(v2 SDL0 起;docs/self-improve-plan-v2.md §1 G1 / G2)

> 兩個機判指標:**「有閘 / 工具的 pitfalls 列占比」**(`docs/pitfalls.md` 提到閘 / 工具的資料列 ÷ 總資料列;只增不減)與 **lessons 帳本分布**(`tools/lesson-lint.sh` 統計行;**`open` 必須 = 0**,`debt` = 登記的債)。量測指令:分子 = `grep -E '^\|[^|-]' docs/pitfalls.md | grep -cE '閘|gate|verify\.sh|audit-offline|lint|selftest|eda-run|eda-resume|tree-snapshot|plan-tests'`;分母 = 同式把 `grep -cE …` 換成 `grep -vcE '^\|[ -:]*\|'`。

| 迭代 / 日期 | pitfalls 資料列 | 提到閘 / 工具的列(占比) | `verified-on` 標記 | lessons:landed / open / debt | landing tool / skill / pitfall / debt | 出處 |
|---|---|---|---|---|---|---|
| v2 盤點(2026-12-22,SDL0 前) | 258 | 49(**19%**)| 2 | (無帳本)| — | plan v2 §1 G1 / G2 |
| SDL0 進料帳本(2026-12-22) | 260 | 53(**20%**)| 4 | **40 / 0 / 8**(48 列;回填 v1 F1–F26 + handoff F1–F16 + pitfalls #190/#291 + 本輪 5)| 29 / 8 / 3 / 8 | `tools/lesson-lint.sh`;`_builds/audit-sdl0.log` |
+| SDL1 proven 層(2026-12-22) | 262 | 55(**21%**)| 6 | **43 / 0 / 9**(52 列;本輪 +4 = landed 3 / debt 1)| 32 / 8 / 3 / 9 | `tools/lesson-lint.sh`;`_builds/proven-*.tsv` |

---

## 4. 構面 ④:Workflows Less Problem(流程問題更少)

| 迭代 / 日期 | SL1 chaos 閘覆蓋數 | 孤兒進程事件(F3 類) | 長跑打斷 / 未落盤事故數 | 實證與出處 |
|---|---|---|---|---|
| 歷史實害(2026-12-13,修前) | 0/4 | **1 次**(`gcd_0023` 孤兒 vvp 燒 3h) | 已記案(背景 job 打斷 baseline、平行 session 清 untracked 檔 ×2、長跑中編輯腳本) | `docs/pitfalls.md:190,213,221`、`docs/self-improve-plan-v1.md:40,43`、`AGENTS.md:74` |
| Iter 0 / 第一圈實證(2026-12-14,`87544b0eb`) | **0/4** *(註:既有 verify 89 閘另含 3 筆拒收對拍 — selftest 無產物、orfs 白名單、ngspice starter)* | **0 殘留**(實證:`gcd_0023 × 8s` 預算 → `killpg` 終止行程群組 + 零殘留 vvp) | **待測** *(自 SL0 起每迭代歸零追蹤)* | `tools/agentbench/ab.py:28-39,105-119,198-212`、`docs/self-improve-plan-v1.md:52-63`、`tools/verify.sh:499-583` |
| SL1–SL3(`050d4b870`…`65c483a81`) | **4/4** | 0 | 0 | `docs/self-improve-plan-v1.md` §4 |
| SL5 探針迭代(2026-12-15/16) | 4/4(不變) | 0 | **派工協定事故 3 類**(皆 runner 端,非 repo 腳本):盲重派 3 派、多寫入者互撞 ≥10 題、定稿後晚寫使 1 題判決翻盤(gcd_0045,全量重驗才抓到);另「長跑中編輯腳本」舊坑復發 1(§3.2)| 協定 v2:**stall ≠ 死亡**、每嘗試獨立目錄、`DONE` 收案、收案後全量重驗對帳;重現性驗收收進 repo(`ab.py sweep` + `diff`,§6)|
| 工具迴圈迭代(2026-12-17) | 4/4(不變) | 0 | **派工協定事故 0**(14 派 / 14 題:盲重派 0、互撞 0、判決翻盤 0;全數硬停收案、合併終態重驗零差);「長跑中編輯腳本」舊坑復發 1(累計 2;§3.2)| 協定 v2 續用 + 工具迴圈任務書;用量改查 usage DB(計畫 F25)|

---

## 5. 構面 ⑤:Agent Solve Problem Improve(Agent 解題能力提升)

> 門禁:`harness-error > 0` 或未達兩次 run 零差者,不得宣稱能力分數。正向控制僅證明題目與 verifier 可解,不計入 agent 分數。

| Benchmark 線 | 題數 | stub 基線 PASS(下限) | 正向控制(可解性上限) | Agent PASS(SL5 起) | 失敗 `class` 分布 | 出處 / 量測指令 |
|---|---|---|---|---|---|---|
| **AB2 CVDP** | **268** *(SL3 解鎖完成:SL2 208 → SL3-A +20 評估器 → SL3-B +40 cid007 face;拒收 34 題全歸類)* | **0 / 268**(兩輪零差 ✅ SL3 後 `_builds/sl3-full/`,五桶 157/17/93/1/**0**) | 3 題手解/手寫 PASS(`8x3_priority_encoder_0001`、`16qam_mapper_0001`、`Carry_Lookahead_Adder_0005` = CLA_0005)+ 1 錯解 FAIL(`scrambler_0001`) | **樣本面(GLM-5.4,2026-12-16;`comparable: no`)**:60 分層樣本 單發 **36/60** → feedback-1 **47/60** → feedback-2 **48/60** → toolloop-1 **48/60**(同 14 題 0 翻轉);全量 268 待排 | stub:validity 157 / compile 17 / tb-fail 93 / timeout 1 / harness-error **0**;agent 樣本終態(60 題):pass **48** / tb-fail **11**(功能 10 + cid007-synth 1)/ compile-error **1**(encoder — 工具迴圈硬停時未修完)/ validity 0 / timeout 0 / harness-error **0**(單發 = 36 / 21 / 1 / 2 / 0 / 0)| `docs/agentbench-cvdp-baseline.md`;量測:`agentbench.sh run` 全集 ×2(tmux + stage PATH/LD)|
| **AB3 sky130**(`gcd-floorplan`) | 1 | **0 / 1**(stub 兩次 run 零差 ✅ 2026-12-14:`--cmd true` → validity FAIL(config.mk 缺),`class=validity`;`_builds/ab34-stub/`)| good 解 **CLOSE 3/3**(全流程 + DRC 0 + WNS≥0) | **1/1**(單發即過;分層樣本面)| pass 1 / harness-error **0** | `docs/agent-ic-baseline.md:64`、`tools/verify.sh:541-557` |
| **AB4 ADB**(`mux-8to1-pvt` + `ahuja-pvt`) | 2 | **0 / 2**(stub 兩次 run 零差 ✅ 2026-12-14:兩題 validity FAIL(circuit.spi 缺),`class=validity`;`_builds/ab34-stub/`)| 官方公開解:`mux` **5/5**、`ahuja` **8/8** | **0/2**(單發 → 回饋兩輪 → 工具迴圈,PASS 數不變;ahuja 零產出 → 可模擬 4/8、mux 1/5;工具迴圈兩題都沒呼叫 `sc spice`)| tb-fail **2**(ngspice 量化閘)/ harness-error **0** | `docs/agent-ic-baseline.md:54,65`、`tools/verify.sh:560-583` |

---

## 6. 迭代日誌與 SL4 A/B Diff 紀錄

> 每完成一輪(SL0–SL5 或專項優化)在此追加一列,寫明單一變因、影響構面(①–⑤)與機判 diff 證據。

| 輪次 / 日期 | git | 單一變因 | 對應構面 | 機判 diff 證據(baseline → 新值) |
|---|---|---|---|---|
| 第一圈實證(2026-12-14) | `87544b0eb` | `ab.py` `Popen(start_new_session)` + `killpg(SIGKILL)` 收屍(F3 修復) | ②④ | 孤兒殘留:歷史 3h 孤兒 vvp → `gcd_0023 × 8s` 預算 **0 殘留**;darwin verify **89/0/0** 全綠(`docs/self-improve-plan-v1.md` §1.2b) |
| Iter 0 基線收口(2026-12-14) | `eebd442f6`+ | 建立五構面 baseline 彙總帳本與 §4b 對照表(未動工具鏈/harness 程式碼) | ①–⑤ | 盤點五構面現值與「待測」量測點,作為 SL0–SL5 迭代比對起點 |
| SL0 + 建置計時點(2026-12-14) | `bd7541750`+ | `ab.py` 新增 `classify_result` / `class` 欄位 / `report` 五桶聚合 + `builder/common.sh` `run_component` 印 `(Ns)` | ①②③ | CVDP 209 題重判與分數檔零差(`sweep1≡sweep2`):validity **142** / compile-error **12** / tb-fail **53** / timeout **1** / harness-error **1**(抓出 `fsm_seq_detector_0023` TB 缺 `test_runner`);`run_component bzip2` 實測印 `(3s)` |
| [基線 ①] darwin 冷建首測 + 兩個冷路徑修復(2026-12-14) | `555ded056`+ | 冷建量測本身(無代碼優化變因;順帶修 magic bash 3.2 空陣列 + cocotb egg 平鋪) | ①②③④ | 冷建 **2121s** / 58 組件全綠(run1 失敗點 2114s@53 抓 magic bug);暖重跑 **1820s**(僅 −14% = 無跳過閘的直接證據);新樹 verify **89/0/0** + regression **64/0/2 零差** + audit PASS;pitfalls **+2**(構面 ④:冷路徑首測兩雷) |
| SL1 chaos 閘 + linux 冷建首測(2026-12-14) | `050d4b870`+`39ea17a6f` | SL1 四閘進 verify(89→93;單一變因 = 監管者自保/拒收覆蓋)+ pypkgs pipefail 無聲死修 | ②③④ | verify **93/0/0**(darwin 主 session 複跑 + linux 容器內,**兩平台**)、chaos 段 **5–6s**;linux 冷建 **1648s**(58/58,Top:xls 306/openroad 239/yosys 146)+ regression **66/0/0** + audit PASS(`39ea17a6f` 全鏈);pitfalls 135→**138**→**139**;linux 暖重跑 **1967s**(NPROC=9 受限:`-j18` 撞 15.66GiB VM OOM)— `[基線 ①]` 兩平台四數據點齊 |
| SL2 轉錄時自檢(2026-12-14) | SL2 產生器自檢 + `fsm_seq_detector_0023`/12 題轉錄根因修 | ②③ | harness-error **1→0**;五桶 SL0(142/12/53/1/1)→ SL2(**144/11/52/1/0**);測量面 209→**208**(拒 7 解鎖 6);交集 202 overall 零差、sweep1≡sweep2;`[基線 ②⑤]` AB3/AB4 stub 兩次 run 零差(0/3)|
| SL3-A 決定性評估器(2026-12-14) | `e07e854d4` | seed 固定 RNG 展開(SEED=20261214)+ 白名單算式評估;literal 快路徑不變 | ②③⑤ | 測量面 208→**228**(解鎖 20:ambig_sweep 17→4、bad_params 11→4);**既有 208 題 byte-identical**;官方 runner oracle 對拍 20/20;S0 樣本 34→56;煙囪 20/20(reject 0);pitfalls +3(§3.2)|
| SL3-B cid007 face(2026-12-14) | `65c483a81` | cid007 synth/lint face 轉錄 + `cid007-synth`/`cid007-lint` verifier + demo 對拍閘(verify 93→**95**)| ②③⑤ | 測量面 228→**268**(face 40:synth 16 併 cocotb2 + lint 21 併 + lint-only 3);五桶 SL2(144/11/52/1/0)→ SL3(**157/17/93/1/0**,harness-error 維持 0;分解 = 舊 208 桶完全一致 ✅ + 評估器 13/2/5 + face 4/36);兩輪 sweep **268/268 零差**;darwin verify **95/0/0**;SELFTEST 全量 268 reject=0(含 D3 face 隔離煙囪)|
| SL5 agent-in-loop 迴圈第二圈(2026-12-16)| `1f6bb6c86`+`6d7b6bda4`(harness)/ runner 端派工協定 v2 | 一個變因 = harness 回饋通道(`ab.py feedback` + `run --rounds` + AB1b 呼叫計數 shim + report 依題視圖 + `sweep`/`diff`;selftest 五 → 十斷言)| ②③④⑤ | 回歸:verify **96/0/0 兩平台**(閘數不變)+ audit PASS;SL4 A/B 零差(stub 268/268、agent 63/63)。重測(63 題分層樣本面;26 個 FAIL 題各派 1 次,assert 級回饋、禁工具):**37/63 → 48/63**(45 分預算內 45/63)→ 第二輪 5 題 **49/63**;樣本面五桶 單發(37 / tb 22 / compile 2 / validity 2 / harness-error 0)→ 終態(**49 / 14 / 0 / 0 / 0**);收案後全量重驗 **63/63 與逐題收案帳零差**;AB1b 首批 = 工具呼叫中位 7/派(上限 12)、token 中位 38.5 萬/派、牆鐘中位 62 分/派;派工 31 派 / 26 題 — 盲重派 0、互撞 0、判決翻盤 0(run-1 = 3 / ≥10 題 / 1);pitfalls +3(§3.2);新燃料 = 計畫 §1.2 F13–F17 |
| VeriScope 收錄(2026-12-16)| 本輪 | 新增評測面(非 harness 變更):`taskpack/veriscope/` **501/568 題**轉錄 + `tools/make_veriscope_taskpack.sh`(V1–V4 自檢;67 題 dataset 缺陷拒收全歸類)| ⑤ | 既有面零差(CVDP/adb/sky130 taskpack 檔零變更;stub 重掃 = 零差 by construction)。新面首測 = stub 管線掃描 **501 題 0 PASS / 501 compile-error / 0 harness-error**(退化 TB 已拒收的對偶證據);手解 3 題(001_and_gate、023_bitwise_xor、235_parity)**3 PASS**、錯解 **FAIL(tb-fail)**;`check` **776 pack / 612 識別字零外洩**;selftest 十斷言 PASS;discoveries = 61 退化 TB(TB 不例化 DUT = 上游品質)入 todo §G |
| SL5-b ① 工具迴圈 = 迴圈第三圈(2026-12-17)| `dbb23ba12`+`5c1885e79`+`8c7ba91ba`(harness)/ runner 端包裝腳本 + 洩漏稽核 | 一個變因 = agent 端工具迴圈(`ab.py selfcheck`:compile / lint / synth 面積 / sim 自備 TB / spice + 呼叫預算 + 任務書自檢段;selftest 十 → 十二斷言;附帶修相對 `--roots` 的 `AB_SRCS` 絕對化)| ②③④⑤ | 回歸:verify **96/0/0 兩平台**(閘數不變)+ audit PASS;SL4 A/B 零差(stub 275/275、agent 63/63)。重測(同 14 個 FAIL 題各派 1 次,上限 20 次自檢):**0 / 14**(45 分口徑亦 0)→ 63 題面 **49/63 不變**(五桶 49/13/1/0/0);收案後全量重驗 **63/63 與逐題收案帳零差**;自檢 23/280(compile 4 / synth 3 / sim 16)、自備 TB 12、洩漏稽核 0;用量(usage DB 口徑)14 派 = 5.19M token、工具呼叫中位 9/派、牆鐘 88–90 分全數硬停;時間拆分 = 工具 14.6 秒 / 完成請求 69% 在等首 token / `length` ×5(125 分鐘全損);派工 14 派 / 14 題 — 盲重派 0、互撞 0、判決翻盤 0;pitfalls +5(§3.2)、舊坑復發 +1;新燃料 = 計畫 §1.2 F18–F25 |
| SL5-b ② 降思考量 = 迴圈第四圈(2026-12-19)| runner 端(agent 定義 `subagent-glm54-high`;harness 無代碼變更)| 變因 = `thoughtLevel` max → high + 並發 ≤ 4 | 同 14 題 **0/14 → 4/14**;45 分口徑 **1/14**;63 題面 **53/63**;token 5.19M → **50.1M**;`length` 5 → 7 次 | **未重跑**(harness 未改;SL4 A/B 沿用 `8c7ba91ba` 的 96/0/0 兩平台)| 協定事故 0(14 派 / 14 題、盲重派 0、對帳差 0);協定**超額** 2 題(工具呼叫 49 / 65,上限 40)| variant 每派必驗;工具上限改機制強制 |
| Benchmark 擴充:ADB 2→46、RTLLM 0→40(2026-12-17)| 本輪 | 新增評測面 + harness 小功能(metric 層、逐 verifier 回饋政策、verify 路徑報錯 rc 2、sim-iverilog `srcs` 前導源、ADB 判定層 `judge.py`;selftest 十二 → 十五斷言;verify 96 → **100**)| ②③⑤ | 既有面零差:CVDP 268 / VeriScope 501 的 taskpack 檔零變更;verify **100/0/0 兩平台**(darwin + linux 斷網容器)+ audit PASS;`check` **860 pack / 703 識別字零外洩**;ADB 兩平台雙向自檢 = 正控 **46/46**、負控 **46/46**(darwin 與 Linux 同值;最終 verifier 重跑);RTLLM 正控 40/40、stub 40/40;新面對偶證據 = starter / stub 兩平台 0 PASS;拒收留痕 = ADB 4 題(`DYNAMIC_REJECT`:平台數值差 ×3、需 FFTW ×1;`--selftest` 驗表新鮮 4/4)+ RTLLM 10 題(8 官方參考解在 iverilog 不過自家 TB、2 模組名不符);pitfalls +18(§3.2)、舊坑復發 +1;discoveries = 官方 ngspice binary 連 `libfftw3`(suite 無 → `fft` 頻譜題不可比)、官方數字定義在 Linux/glibc(macOS 的 libc 亂數流 / libm 使邊際 MC 題不可比 — 照 provenance 建 ngspice-46 重跑數值相同,版本不是因)|
| ADB 計分面補完:vendor fftw + 平台閘(2026-12-17)| `cfdcba8da`(程式)+ 本輪(baseline docs / 帳本 / handoff)| 單一變因 = 工具鏈組態(ngspice `--with-fftw3`,vendor fftw 3.3.11)+ harness 平台閘(`platforms:` / SKIP rc 3 / `--allow-platform`);selftest 十五 → 十六斷言;verify 100 → **102** | ①②③⑤ | 兩平台全鏈:darwin verify **102/0/0** + regression **64/0/2**(1787s)+ audit PASS;linux 斷網容器全量乾淨建置(59 組件,`BUILD_NPROC=9`,sum 2700s)→ verify **102/0/0** + regression **66/0/0**(1947s)+ audit PASS;**兩平台 baseline diff 皆零差**(無 suite 集合 / 狀態變化);ADB 雙向自檢全量重掃(ngspice binary 已換 → 舊結果作廢):darwin 一般題正控 **47/47**、負控 **47/47**,平台限定題 3 = 預設 SKIP、強制評分正控仍 FAIL、負控 FAIL;Linux 正控 **50/50**、負控 **50/50**(3 題平台限定題在支援平台正常計分);mixer 官方解 7/7、確定性檢查與官方 reference 逐位數相同;`check` **864 pack / 708 識別字零外洩**;產生器 `--check` 0 mismatch;pitfalls +4(§3.2)、舊坑復發 0 |
| SDL0 進料帳本 = v2 第一圈(2026-12-22)| 本輪(commit 見 git log `loop: SDL0`)| 單一變因 = 教訓帳本 + lint + 復盤進料(不動工具鏈 / harness / verify.sh)| ③④ | `docs/lessons.tsv` 0 → **48 列**(landed 40 / open 0 / debt 8;landing tool 29 / skill 8 / pitfall 3 / debt 8);audit +1 PASS「教訓帳本契約」(34 → 35);**負控實證 ×2**:加 1 列 `open` → `E14` → audit **EXIT=1**(`_builds/audit-sdl0-negctl.log`);帳本縮水 → `E15`(selftest);`lesson-lint --selftest` **12 / 12**(正控 1 + 負控 11,首跑抓到本輪 2 個新坑);E13 復發偵測在真實資料上觸發(L0019→L0020、L0030→L0043、L0045→L0046 三對);`eda-retro.sh` 正控 = 現行 handoff 復盤表 **16 / 16 列**、class 猜中 15 / 16(1 列留 `?` 待人);啟動器 SIGPIPE 負控 `eda-run.sh x true \| head -0`:修前 rc=141 → 修後 rc=0;verify **130 / 0 / 0**(darwin 全量,`_builds/verify-sdl0-*.log`);pitfalls 有閘列 49 → **53 / 260(20%)**;舊坑復發 +2(#291、#214 → 兩者升級為閘)|
| SDL1 proven 層 = v2 第二圈(2026-12-22)| 本輪(`loop: SDL1`)| 單一變因 = L1 入口(`tools/proven.sh`:只接線既有 selftest + 每 pack 正控 / 負控抽樣;`baseline.sh proven` 子指令、`local` 的 [0/3]、容器 `PHASES=proven` 進預設序列)| ②③④ | 兩平台 proven **31 checks / 0 unexpected**(darwin 1m46s、linux 1m31s);**負控 ×2**:`proven --selftest`(demo good→bad → rc 1)· 階梯(`baseline.sh local` L1 紅 → **exit 4**,不跑 audit / verify / regression);首跑抓到 3 個新坑(`source common.sh` 帶入 -e、bash 3.2 同行 `local`、自備解檔名 ≠ validity 字面檔名)全部當場升級為 tool;pitfalls +2;lessons +4(landed 3 / debt 1:L0052 verify.sh 暫存塊與 stage_solution 重複 → SDL2 登錄表收編)|
