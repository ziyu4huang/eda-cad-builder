---
name: eda-bench-collect
description: 收錄外部 agent benchmark 進本 repo 的標準動線 — 授權閘、來源快取、決定性轉錄產生器、fail-closed 自檢、回饋洩漏邊界、回歸與帳本更新;附歷次踩坑(症狀 → 根因 → 做法)。觸發時機:評估某個 benchmark 能不能收、要寫或改 taskpack 產生器、轉錄失敗要除錯、 收題後要更新文檔與 verify gate。
---

# eda-bench-collect — 收錄 agent benchmark 的標準動線

**心智模型:題目資料 = 網路機抓 → 產生器 → committed taskpack;評分完全離線、完全機判。
產生器的價值不在「產生」,在「自檢」— 靜默壞題必須在產生時現形。**
先讀 `docs/agent-benchmarks.md`(查證底稿)與 `docs/agent-ic-baseline.md` §4a(逐線判定表),
動工前掃 `docs/pitfalls.md` 的〈Benchmark harness〉段。

## 一、能不能收 — 授權閘與可機判面(先於一切)

| 檢查 | 做法 | 實例教訓 |
|---|---|---|
| 授權在一手來源 | 讀 dataset / repo 的 LICENSE 本體,不信二手摘要的「開源」二字 | CVDP = 雙授權(非代碼 CC BY / 代碼 Apache);ADB = 內容 **CC BY-NC**(商業使用需書面許可 → 不適合進商用部署面,NOTICE 必須寫明)|
| 「repo 沒 LICENSE」≠「資料沒授權」 | 找 HF / Dataverse 鏡像、base image 層、org 的其他 repo | PDAgent leaderboard repo 無 LICENSE,但 HF 有開源 dataset;ADB 的官方結構閘只在 base image 的 `/opt/…`,要經 registry API 拉層才拿得到 |
| 二手數字會過時 | 題數 / 類別數 / PDK 數一律重數 | PDAgent「353 題 + 10 全流程」實為 343 題、主榜非 agentic;ICLayout「92 / 4 PDK」實為 165 / 13 |
| 可機判面多大 | 逐類分:機判 vs LLM 評審 vs 商用工具 vs 純問答 | VeriScope 只收功能面;PDAgent 只有 PlaceReasoner 16 題可收;「sta 11 題」看似機判,實為有答案的全帶圖、無圖的全被抽空 = 0 |
| 不收的理由要留痕 | 寫進判定表與 todo,不刪除候選 | TicTac / PDAgent leaderboard = 無 LICENSE;CLOSER = repo 未公開;RTL-Repo(單行補全、只比文字相似度)、OpenRTLSet(訓練資料集、無規格/TB)|
| LICENSE 的**使用條款**不只看授權名稱 | 逐條讀,特別找「禁止再分發 / 禁止併入第三方 evaluation suite」 | razavi-bench = 授權條款 §3 明文禁止 → 不收(不是「開源所以可收」);AGPL / 授權未明的第三方內容 = 交使用者裁決,裁決寫進 NOTICE 與候選清單(HLS-Eval:使用者裁決照原樣收)|
| 沒有參考解 ≠ 不能收 | 上游不釋出官方解時,驗證目標降為「harness 可跑 + 起始/空交付必 FAIL」,並在文件與 lint 的無正控計數寫明 | CVDP agentic/heavy 157 題:無正控、僅負控;商用工具有關的面(xrun)= 不收並留痕 |
| 體積上限先行 | 快取前先量來源體積;>100 MB 切 external repo、不進 git | CVDP heavy 36 個 repo 以 git bundle 發佈(最大 ~1 GB)→ 設取捨上限;bundle 只在重生時需要,taskpack 自含 |

**分層判決**:同一個 benchmark 可以「QA 面不收、全流程面收」;不要一個 ❌ 把整個 benchmark 劃掉。

## 二、收題動線(鐵則 3:產生器 + 快取,離線端零觸網)

```
vendor/src/<name>-fixture/     來源快取(原樣;audit 對 *-fixture 免 MANIFEST)
  PIN.txt                      URL + commit + 抓取日 + 排除了什麼
tools/make_<name>_taskpack.sh  決定性轉錄器(同快取重跑 byte-identical)
tools/agentbench/taskpack/<name>/<task>/{task.yaml,NOTICE.md,public/,private/,selftest/}
```

1. **快取**:`rsync -a` 時 exclude 一律錨定(`/README.md` 不是 `README.md` — 未錨定的
   basename 樣式會比對所有子目錄)。官方 reference / 量測值(`results/reference.json`)
   不進 repo;官方 `solution/` 若是公開交付物,取為 `selftest/good`(正控)。
2. **註冊**:`tools/build.sh` 的 `cmd_check_units` 把新快取加進 unit B,否則 audit 報「無 unit 歸屬」。
3. **轉錄器**:`--check` 模式重算並 byte 對照(含 exec bit)— 任何改動之後必跑。 (*2026-12-17 Benchmark 擴充輪:rsync exclude 未錨定 — pitfalls harness 節*)
4. **鏡像來源 = 官方的部署清單**:容器型 benchmark 以 Dockerfile 的 COPY 行為唯一真相 (*2026-12-17 ADB 容器型轉錄:`tools/agentbench/adb_transcribe.py` 以 Dockerfile COPY 行為唯一真相*)
   決定哪些檔進 `private/`,不要用「看起來像」的規則。
5. **回歸**:`tools/verify.sh` 留 good→PASS / starter→FAIL 兩個閘(抽樣),全量自檢掛 tmux;
   **兩平台各跑一輪**(Linux 斷網容器跑同一份 pack)— 類比簽核題的邊際檢查會分平台;
   平台限定題另留一個閘(預設 SKIP rc 3、`--allow-platform` 後負控仍 FAIL);
   `ab.py check`(私有識別字不得進 `.agents/skills/`)、selftest、audit、SL4 日誌列。
6. **預算**:以正控 wall 標定(取全題最大值,至少 4–5× 餘裕),把證據寫進 README; (*ADB 900s = 最慢正控 wall 的 4.7×;`tools/agentbench/taskpack/adb/*/task.yaml` 的 budget 欄*)
   agent 的解可能比參考解更慢(更大電路、收斂更差),不要只看中位數。

## 三、自檢三層(缺一不可)

| 層 | 做什麼 | 抓什麼 |
|---|---|---|
| **S0 單元自檢(恆開)** | 轉錄器對合成樣本立斷言;不過 = 轉錄器自身壞 → 中止 | 每個踩過的形態先變成斷言再修 |
| **靜態 fail-closed** | 改寫後殘路徑 / 未知形態 / 語法複檢 → 拒收並印原因 | 壞路徑不會靜默出廠 |
| **動態雙向** | 跑**真 verifier 管線**:官方解必 PASS(正控)、starter 必不 PASS(負控);負控若 harness-error 同算不過 | 靜默壞題;verifier 不具鑑別力 |
| **對偶證據** | 空交付 / stub 全量掃描應 **0 PASS** | 退化 TB(不例化 DUT,交什麼都過 — VeriScope 61/568)|
| **正控失敗的分類留痕** | 不過的題逐題做階梯對照(轉錄 → 版本 → 平台 → 建置組態),結論寫進**動態拒收表**(原因 + 適用平台 + 證據);表內題不產出,`--selftest` 驗表仍新鮮 | 把「官方解在我這裡不過」的題硬收進來(agent 交出官方等級的解被判 FAIL),或刪題不留原因 |
| **平台限定題**(只差在平台數值時) | 題目照收,`task.yaml` 標 `platforms: [<官方定義平台>]`;`PLATFORM_ONLY` 表載證據;自檢走**兩種模式** — 非支援平台預設必 SKIP(rc 3),強制評分(`--allow-platform`)時正控必 FAIL(還過 = 限定過期 → 除名),負控必 FAIL | 題目整個丟掉(少一個評測面),或反過來在數值不可比的平台照常計分(agent 的好解被判 FAIL)|
| **建置組態缺口 → 補齊再回收** | 階梯第 4 階判定為工具鏈缺口時,補組態(vendor 函式庫 + builder 驗組態結果 + verify gate 對拍)後把題目從拒收表移回;**選配功能要驗「真的開了」**(configure 偵測不到常靜默退回內建實作) | 缺口只記待辦、題目永久 fail-closed;或以為開了選配其實沒開(數字差 8% 卻沒有任何錯誤訊息)|

**目視抽查不可省**:自檢全綠之後仍要 `diff` 原始檔對產物看幾題 — 跨行切片、根斜線被吃、
引號拼接三個 bug 都是自檢之後目視抓到的。

## 四、歷次踩坑(症狀 → 根因 → 做法)

| 症狀 | 根因 | 做法 |
|---|---|---|
| 官方解在離線端 FAIL,log 見 `Could not find include file /app/…` | 官方 verifier 靠**容器檔案系統**解析路徑,程式裡根本沒有對應的替換 | 在工具邊界補解析層(ngspice shim 遞迴改寫沙箱內 deck),不要回頭去改官方 verify 的語義 |
| corner 替換靜默失效、量測全錯 | **容器路徑常量有雙重身分**:同一個名字既當 bench 原文的替換鍵(needle)又當檔案路徑;容器內兩者字串相同所以沒事 | 按**使用位置**分角色:定義 / 路徑位置 → host 運算式;needle 位置(`.replace` 舊值、`re.*` pattern、dict key、`in` 左側)→ 容器路徑字面值 |
| 改寫後的路徑指向 `/benches`、`/reports`(根目錄) | `os.path.join(base, "/x")` 第二段是絕對路徑 → base 被丟掉 | join 前去掉相對段頭斜線;斷言「join 保留 base」|
| 改寫後語法炸(`Perhaps you forgot a comma?`) | 隱式字串串接跨行,常量節點橫跨兩行,逐行切片切壞 | 以**全檔絕對 byte 偏移**套用全部改寫(由後至前)|
| `.spiceinit` 寫到 HOME 的同層 | 根 `/root/` 含尾斜線,子路徑的 `/` 被吃 | 根表統一不含尾斜線;子路徑保留頭斜線 |
| gate 腳本 `unexpected EOF while looking for matching '`` | 單引號段內拼接:段首的開引號已由主迴圈輸出,必須先閉再展開 | `'"$VAR"'` 接回;`sh -n` + `bash -n` 全量複檢 |
| 轉錄器自檢紅,但產物看起來沒問題 | **斷言自己寫錯**(跳脫字元數、編輯數誤算、斷言寫成另一種設計) | 先分「產品壞」還是「斷言壞」,逐條印出實際產物再改 |
| 退化題:空交付也 PASS | 上游 TB 不例化 DUT(只等一下就印成功) | 萃取 top 時要求「有例化模組」;stub 全量掃描須 0 PASS |
| 萃取把有例化的題全判成「無例化」 | body 邊界用 `^endmodule` 錨點,緊湊單行 TB(`…end endmodule`)抓空 | body 邊界 = 到下一個 module 宣告或檔尾(lookahead)|
| 同一份 dataset 內 config 形態不一 | ports 有 dict 與 `"input/8"` 字串兩種寫法 | 先普查全部形態再寫解析器;未知形態拒收 |
| stub 編譯失敗但題目是好的 | 白盒 TB 引用 DUT 內部訊號,hierarchical binding 在 stub 上必敗 | 錯誤層級是階層綁定 → 收題並記差異;真語法錯才拒收 |
| verifier 拋例外被記成 tb-fail | 官方 trap 已寫 fail-closed 零 reward | log 有 `Traceback` → harness-error(管線異常不得記成分數)|
| heredoc python 在迴圈內失敗但看不到錯 | 只記了「fail」沒收到 stderr | 失敗指令的輸出寫檔再讀(鐵則 5);`var="$(cmd \| head)"` 禁用 |
| tmux 內 `source builder/common.sh` 炸 `BASH_SOURCE[0]: parameter not set` | tmux 預設 zsh | tmux 指令整段包 `bash -c '…'` |
| audit 報「無 unit 歸屬」 | 新快取沒註冊 | `tools/build.sh` unit B 加一行 |
| 回饋包外洩隱藏檢查名 / corner 參數 | 沿用「verifier 自印行可信」政策,把官方逐檢查訊息全放行 | 為該 verifier 另立回饋政策:只回最終判定行與對交付檔的結構違規 |
| 官方解整題瞬間全敗(數百 run、總 wall < 1s),逐 run 診斷寫 `expected exactly one literal …` | 常量在 **f-string 內**、f-string 當 needle 傳進 helper(`replace_once(text, old, new)`)— 語法上不是 `.replace` / dict key / `in`,角色分析漏掉 | helper 引數位置的 deck 指引形態 f-string(`.include "{X}"` / `.lib "{X}" sec`)整個當 needle;帶文字標記的其他形態 → 拒收(fail-closed) |
| 官方解只在**邊際**檢查不過(MC worst 差幾 %、DC 解落到另一態);provenance 寫的模擬器版本與 suite 不同 | 照 provenance 換版本重跑**數值一模一樣** → 不是版本。真正差異 = **平台數值**(libc 亂數流餵 `.option seed` 的 MC、libm 收斂路徑);官方數字定義在其 Linux 容器 | 別信單一線索,做階梯對照:① 同 binary 換平台(Linux 斷網容器)② 同平台換版本 ③ 查官方 binary 的連結庫 |
| 頻譜類檢查( spur / IM3 slope)兩平台、兩版本都異常,數值固定不動 | 官方模擬器 binary 連的函式庫不同(例如 FFT 走外部函式庫,suite 用內建實作)→ 頻譜行為不同 | `strings <官方 binary> \| grep -i fftw` 等方式查連結庫;差在建置組態 → 補齊組態(vendor 函式庫 + 開選配 + builder 驗 + verify gate 對拍)後回收題目;補不了才 fail-closed 不硬收 |
| 補了選配(vendor 函式庫 + configure 旗標)之後沒有任何錯誤,但行為看起來還是舊的 | configure 的選配偵測預設「開」但**偵測不到就靜默退回內建實作**,建置全綠;另:`nm` 在 macOS 的符號帶**前導底線**,`grep " T sym$"` 對不到會被誤讀成「沒連結」 | builder 兩道檢查:組態結果檔的 `#define HAVE_…` + binary 的符號(` T _?sym$`,nm 輸出先寫檔再 grep);行為層再立一個 verify gate 對拍已知數字 |
| 子代理回報「自檢全綠」,主樹 `ab.py` 卻直接 Traceback / TypeError | 契約欄位缺漏:**靜態可判的錯不該留到執行期** | 整合前跑 `tools/taskpack-lint.sh`(E1–E7:`task` 必須是加引號字串、verifier 必有 `name/top/dut`、殼存在、腳本有執行權限);`tools/dispatch.ts integrate` 已內建、`selftest` 驗閘本身 |
| 判定成「官方解在我這不過」,查下去其實是**上游本来就**不過 | 只看了上游 README 的分數 | 先查上游自己有沒有釋出參考解與通過紀錄;動到官方 TB 時序的修法 = 判斷題,記進 NOTICE 並向使用者標明(RTLLM clkgenerator:使用者裁決照收)|
| 官方解被判定層歸成「結構違規」,電氣檢查其實全過;抽樣閘全綠、只有全量跑看得到 | 判定層拿**交付路徑**當錨:放寬違規 regex 後,官方其他工具的 OK 行也以交付路徑開頭 → 誤判;官方 checker 的通過行印的是前置轉換後的副本路徑 → 通過偵測失效。且先前的掃描結果是在放寬**之前**跑的(verifier 改過 = 舊結果作廢) | 判定只認官方工具自己的**通過 / 拒收訊號**(通過行、exit code、產物形狀),不以自己的路徑推論;判定邏輯抽成可單元測試的檔,合成輸入立斷言恆開;**verifier 一改就兩平台全量重跑**,不以抽樣閘代替 |

**正控不過時不要猜 — 依「先排除自己、再排除環境、最後才歸給工具」的順序做對照實驗:**

1. **轉錯了嗎**(瞬間全敗 / 例外 / `expected … literal`):保留沙箱重跑,讀逐 run 診斷。 (*2026-12-17 ADB 正控失敗鑑別 3 列 — pitfalls harness 節「正控失敗鑑別」*)
2. **版本嗎**:同 binary 換來源版本重跑 — 數值相同即排除(別被 provenance 的版本欄牽著走)。 (*2026-12-17:provenance 版本線索 ≠ 因果 — 照 pin 重建 ngspice-46 數值相同;`docs/pitfalls.md` harness 節*)
3. **平台嗎**:同一份 pack 丟進 Linux 斷網容器重跑 — 過了 = 平台數值敏感 → 標 `platforms:`。 (*2026-12-17:macOS libc 亂數流 / libm 使邊際 MC 題不可比 → `platforms: [linux]`,見 `tools/agentbench/taskpack/adb` 的 PLATFORM_ONLY 題*)
4. **建置組態嗎**:兩邊 binary 的連結庫 / 組態旗標對照(`strings`、`ldd`、`otool -L`)→ 補組態後回收。 (*2026-12-17:官方 ngspice binary 連 FFTW → vendor fftw + `builder/ngspice.sh` `--with-fftw3`,`cfdcba8da`*)

分類結果有兩種去處,**都是「表 + 自檢驗新鮮」,差在題目收不收**:

- **平台限定表**(`PLATFORM_ONLY`):題目照收,只在官方數字定義的平台計分(harness 平台閘 —
  其他平台 verify/run/sweep 一律 SKIP、不計分、agent 不執行)。自檢兩種模式:非支援平台預設必
  SKIP;`--allow-platform` 強制評分時正控必仍 FAIL(還過 = 限定過期 → 除名),負控必 FAIL。
- **動態拒收表**(`DYNAMIC_REJECT`):整題不產出(轉錄壞、上游缺陷、補不了的組態缺口)。
  `--selftest` 對表內題重跑正控、必須仍不過(過了 = 表過期 → 強制除名)。

這樣工具鏈補上缺口時,自檢會逼著把題目收回來,而不是靜默少幾題。

## 五、回饋與洩漏邊界(恆定)

- 回饋通道(`ab.py feedback`)default-deny;新 verifier 先問「官方 agent 在自己的環境看得到
  這一行嗎?」看得到才進 outcome 級。
- skill / 文件不得出現私有題識別字 — `agentbench.sh check` 是 verify gate;寫 skill 用通則
  詞(「官方結構閘」),不寫私有檔名。

## 六、體積與收尾

- taskpack 是純文字,KB 級 / 題;超過 100 MB 的 collateral 一律切 external repo。
- 產物(NOTICE、task.yaml、pin 記錄)只寫 **repo 相對路徑** — 絕對路徑含本機帳號,且換機器
  `--check` 會全數 mismatch;`--check` 換一個 cwd 再跑一次,push 前
  `git grep -n '/Users/' origin/main..HEAD` 掃一次。
- 收題後同步:`tools/agentbench/README.md` 題目集與 pack / 識別字數、`docs/agent-benchmarks.md`
  查證表、`docs/agent-ic-baseline.md` §4a 判定表與優先序、`docs/todo.md`、
  `docs/baseline-metrics.md` §6 一列 SL4 證據、README 里程碑;verify 項數有變就更新。
