# Local LLM Server — 發展計畫與提案(草案 v0,2026-12-27)

> 定位:**「local llm server」= 這台 Mac(以及任何 Apple Silicon 機器)上給 agent 用的本機 LLM 推理後端。**
> 目前只跑 Qwen4-35B-A3B,但整個設計以「可換模型、可加速、可被 agent 自己調校」為目標。
> 本文是提案,不是完成報告;§9 列出需要你拍板的事項。

---

## 0. 摘要

- 已上線(commit `5a4e90ce8`):launchd 守護的 llama.cpp 後端(`llama-srvd`,透明 proxy :1235 → llama-server :1236,控制 API :1237)、選單列 App、DSH plugin(`@local/llama-server`)、以及一條「候選 → 閘門 → 晉升 → 帳本」的調校迴圈(`bench.mjs`),目前唯一晉升的候選是 `-fa on`(+16.5 % decode)。
- 網路研究結論:**下一個最值得測的是 DFlash2 speculative decoding**(Qwen4-35B-A3B 有現成 395M drafter,同級 M5 Ultra 實測 +34~43 % decode),**但我們的 Homebrew llama.cpp 1.2.0(b13368)缺少 Qwen4 的 DFlash2 tap 修正(PR #33695 在我們的 build commit 之後 5 小時才合併),Homebrew stable 又不會再有新瓶** → 必須本地從 source 編譯(你的「Homebrew 不夠就本地編」條款正式觸發)。
- 提議把它拆成獨立 repo `local-llm-server`(保留 git 歷史),推上 GitHub,附一鍵重建;DSH plugin 成為該 repo 的一個子目錄;agent-native = OpenAPI 控制 API + MCP server + `AGENTS.md` 迴圈契約 + skill + 機讀帳本。
- 迴歸閘:分層 baseline(T0 微觀 / T1 合成 / T2 agent 追蹤重播 / T3 品質 / T4 浸泡),晉升只走 PASS,加上每日 canary 偵測「升級 llama.cpp / macOS 之後變慢」。
- LM Studio:**本體已無用可移除,但 `~/.lmstudio/models` 裡有 3 樣東西是活的**(Qwen4 GGUF 正被伺服器讀取、RadixArk DFlash2 drafter 是下一個實驗、bge-m3 是 embedding 候選),要先搬再刪;另外 30 GB 的 MLX 版 Qwen4 + 4.7 GB extensions 是純垃圾,可直接刪(見 §7)。

---

## 1. 現況與定位

| 層 | 現況 | 驗證 |
|---|---|---|
| 推理引擎 | Homebrew `llama-server` 1.2.0 b13368(commit `7b923e60a`,2026-12-16 10:23Z),`--jinja -fa on` | 生產中 RSS ≈ 37 GB |
| 守護程式 | `srvd.mjs`:on-demand 冷啟(暖頁快取 3 s / 冷 6 s)、閒置 30 min 卸載(記憶體 <25 % 時 5 min)、手動 stop = hold(503)、pin、reload | `launchd com.dsh.llama-srvd` |
| 介面 | 選單列 `llama-bar.app`、DSH 側欄面板 + footer 狀態 pill、`llama_server` tool、`/llama-server` 命令、CLI `llama-srvd` | 面板視覺尚未由人眼確認 |
| 調校迴圈 | `bench.mjs run\|gate\|promote\|ledger`;6 候選、1 晉升、全部入帳 | `_builds/llama-tuning/ledger.tsv` |
| 模型 | Qwen4-35B-A3B Q4_K_M(lmstudio-community)+ mmproj BF16,CTX 524288,PARALLEL 2 | DSH route `llamacpp/qwen4-gguf` |

「可以做得更好」的三個層次,對應到本計畫的三條主線:

1. **同一個模型跑更快** → speculative decoding(DFlash2 / MTP / ngram)、flags、runtime 升級(§2、P1)。
2. **換更好的模型或量化** → 模型註冊表 + 多模型路由(UD-Q8_K_XL、GLM-4.7-Flash、小模型 sidecar…)(P4)。
3. **系統自己變好** → agent 可執行的調校迴圈 + 知識帳本 + 迴歸閘(§4、§5、P2–P3)。

---

## 2. 網路研究結論(2026-12-27)

### 2.1 關鍵發現:Homebrew 的 llama.cpp 落後 master,DFlash2 需要 source build

| 事實 | 證據 |
|---|---|
| Homebrew `llama.cpp` stable = **1.2.0**,與 GitHub 最新 release `v1.2.0`(2026-12-16 10:52Z)相同;`brew outdated` 無更新 | `brew info`、`gh api .../releases/latest` |
| 我們的 build commit `7b923e60a` = 「bump version to 1.2.0」(10:23Z) | `llama-server --version`、`gh api .../commits/7b923e60a` |
| Qwen4 DFlash2 修正 **PR #33695 於 15:07Z 才合併**,我們的 commit 落後它 14 個 commit | `gh api .../compare/6d44fea...7b923e60a` → `status: behind, behind_by: 14` |
| 沒有這個修正,Qwen4 上 DFlash2 的 acceptance 塌到 **0.15–0.19**;有修正 0.428 / 130 t/s | [ponzles 模型卡](https://huggingface.co/ponzles/Qwen4-35B-A3B-DFlash2-FP4-GGUF/blob/main/README.md) |
| 之後 master 還有一串 DFlash 修正(#34202 共用 compute buffer、#35642 在 target 裝置收集特徵、#35189、#35226、#34254、#34431、#34791) | `gh api search/issues` |

結論:**DFlash2 實驗的前置是「本地編譯 llama.cpp master(釘在 ≥ #35642 的 commit)」**,然後把「升級 runtime」本身當成一個候選跑閘門(見 §5),升級若讓任何 guard 掉 >2 % 就不晉升。編譯環境齊備:Xcode、cmake 4.4.4、Python 3.15;M5 Max 編譯約 5–10 分鐘。

### 2.2 候選清單(依預期效益排序)

| # | 候選 | 外部證據 | 對 M5 Max 的預期 | 風險 / 備註 |
|---|---|---|---|---|
| A | **DFlash2 drafter**(`-md Qwen4-35B-A3B-DFlash2-MXFP4.gguf --spec-type draft-dflash2 --spec-draft-n-max 4`,`p_min 0`) | M5 Ultra(strata-poly 引擎,UD-IQ2_XS,8K ctx):no-draft 107 → DFlash2 Q8_0 **145 t/s(+34 %)**、Q4_0 154(+43 %),acceptance 40/66;2×RTX 3090 n_max=4 最佳(104 t/s,acceptance 0.42);unsloth 在 Metal 上量到 **depth 5** 最好、depth 2 最差 | 短中 ctx **+15~35 %**;深 ctx(agent 50–100K)未知,可能縮到 +5~15 %,也可能被拒 | Qwen4-35B-A3B 是 active 3B 的 MoE,target 一步本來就便宜,verify 多 token 的相對成本比 dense 模型高(MTP 就是這樣被拒的);必須用 tg32k / tg100k 量。drafter 211 MiB(ponzles 現成 GGUF);RadixArk 原始 safetensors 已在 `~/.lmstudio/models/RadixArk/` |
| B | **runtime 升級**(source build master) | 含 A 的前置修正 + 一系列 DFlash / fit 改善 | 本身可能 ±0~3 %;是 A 的門票 | 走同一個閘門;`runtime/llama.cpp.pin` 只在 PASS 時推進 |
| C | **換量化:unsloth UD-Q4_K_XL / UD-Q8_K_XL** | unsloth PR #494:M5 Max 上 UD-Q4_K_XL + MTP draft=2 **121.9 t/s**;polystrata 全部 M5 數據都用 UD 量化 | 品質 ↑(dynamic quant);UD-Q8_K_XL(62 + 22 GB PLE)在 128 GB 放得下,decode 預估 −20~30 % | 我們先前 MTP 被拒可能與 lmstudio-community GGUF 的 PLE 表量化有關 → 值得在 UD 量化上重測 MTP draft=2;需要品質閘(KLD / 任務分數)而非只看速度 |
| D | **DBlaze-FT drafter**(nxtlvltech/DBlaze-FT-Qwen4-35B-A3B) | RadixArk drafter 在 **agent / tool-calling 提示**上的重訓版 | agent 工作負載 acceptance ↑ → 直接對應我們的用途 | 需自行轉 GGUF(`convert_hf_to_gguf.py --target-model-dir`,要 torch 環境);排在 A 之後 |
| E | **MTP draft=2 重測**(在 UD 量化 + 新 runtime 上) | unsloth #494:2 drafts 121.9 vs 3 drafts 110.6 t/s | 先前在 Q4_K_M 全深度被拒;換量化後可能有不同結果 | 低成本,併入 C 的實驗矩陣 |
| F | `GGML_METAL_RESIDENCY_KEEP_ALIVE_S`(預設 180 s) | [ggml-metal-device.m](https://huggingface.co/wfsverherdvvsv/my-cool-model/blob/main/ggml/src/ggml-metal/ggml-metal-device.m):residency set 180 s 沒用就被 OS 回收,背景 heartbeat 維持 | agent 每輪間隔常 >3 min → 影響的是 **閒置後 TTFT / 首 token 延遲**,不是穩態 t/s | 新增指標 `ttft_after_idle`(5 min 閒置後首 token);設 1800 s 比較 |
| G | `--poll` / `-t 1` / `--load-mode mlock` / `--no-host` | [Dory-Beam SPEED.md](https://huggingface.co/ProCreations/Dory-Beam-4B-GGUF/blob/50eeb93/SPEED.md) 在 M4 Max 上 threads=1 + poll 50 最佳(4B 模型,未必遷移) | 各 ±0~3 % | 便宜,一次掃完 |
| H | **多工作階段 KV 停車**(WarmCtx 類) | [WarmCtx](https://pypi.org/project/warmctx/):session 數 > slot 數時,以 token 前綴精準還原 KV,並用引擎的 `cache_n` 自證不是假命中 | PARALLEL=2,agent + 子代理常超過 2 條 → 切換時重算 prefill;還原命中可省數十秒 | 這是功能不是 flag;llama-server 有 `/slots/{id}?action=save\|restore`,可在 proxy 層做;排 P5 |
| I | 替代 runtime:omlx(MLX)、strata-poly(自製 Metal 引擎) | omlx PR #7061 宣稱 Qwen4 + DFlash 在 M5 長提示後 decode +21 %;strata-poly 的 M5 Ultra 數據即 A 的來源 | 可能再快,但依賴整個換掉 | K0089:LM Studio 的 MLX 包裝會 loop;omlx 是另一套,要過「loop 探針」guard;只評估不承諾 |

已測且拒絕/中性(帳本有記,不重做):`-b 2048 -ub 1024`(reuse +91 %)、`--kv-unified --cache-ram`、拿掉 `--mmproj`(RSS 不變)、KV q8_0(深 ctx 更慢)、MTP on Q4_K_M。

### 2.3 誠實的預期

- 最大的成本仍是 **KV 深度**:decode 從 77.6(0 ctx)掉到 50.2 t/s(262K)。任何 flag 都抵不過「讓 agent 的 context 短一點」;這條屬於 DSH / agent 層的 context 衛生,本計畫只在指標上把它量出來(tg100k),不在伺服器端硬解。
- DFlash2 若在 tg256 有 +20 %、tg32k 有 +10 %,就是至今最大的單一改善;若深 ctx 掉到負,就只在「短互動」profile 開,或拒絕。由閘門決定,不由預期決定。
- 噪音 ±8 %(OrbStack / 其他 session 同時跑)→ 每個候選至少 3 reps 取中位數、兩次獨立全跑同號才算數(K0087)。

---

## 3. 階段計畫

| 階段 | 內容 | 產出 | 驗收 | 估時 |
|---|---|---|---|---|
| **P0 模型搬家 + LM Studio 清理** | `~/.lmstudio/models` 的活檔(Qwen4 GGUF+mmproj、RadixArk DFlash2、bge-m3)搬到 `~/Models/local-llm-server/<model>/`(同卷 mv,秒速;記 SHA-256 進 registry)→ 改 `server.conf` → `/reload` → 一則真實請求驗證 → 刪 `~/.lmstudio`(75 GB)、`/Applications/LM Studio.app`、`.zshrc`/`.profile` 的 `lms` PATH 段 | 模型存放區與 repo 分離(34 GB 不進 git) | reload 後 `route-check` 子代理回覆正常;DSH provider 不需改(route 不看檔案路徑) | 1 h |
| **P1 source build + DFlash2 閘門** | 釘 commit(≥ #35642)編譯 `llama-server/llama-bench/llama-cli/llama-quantize` → 裝到 `~/.local/opt/llama.cpp-<sha>/` → 先量「runtime 升級」候選 → 下載 ponzles MXFP4 drafter → DFlash2 n_max ∈ {2,3,4,5,6} 掃描 → 晉升或拒絕 → 帳本 + 知識 | `runtime/llama.cpp.pin`、新 ledger 列、更新 `docs/DETAIL.md` | 每個候選都過 §5 的閘;acceptance 從 server log 讀出並入帳 | 3–4 h(含 bench 佔用生產 daemon 的時間) |
| **P2 獨立 repo + plugin + CI** | `git subtree split -P dsh-plugins/llama-server` → `local-llm-server`(歷史保留)→ `gh repo create` → 重構目錄(§6)→ `bin/bootstrap.sh` 一鍵重建(build runtime、bar、launchd、plugin、registry)→ GitHub Actions(ubuntu + 假 llama-server stub 跑單元測試)→ eda-cad-builder 保留指標、移除副本;`llm_doctor` 改盯 llamacpp route | GitHub repo、可重建 | 在乾淨 clone 上 `bootstrap.sh` 從零到 `/status` ready;DSH `Tool.listTools` 見 `llama_server`;Actions 綠 | 3–4 h |
| **P3 baseline / 迴歸閘硬化** | `bench baseline`(T0+T1+T3 → `BASELINE.md`/`.json`,任何人可在自己 Mac 重跑)、`bench verify-baseline`、`bench canary`(launchd 每日廉價子集,回歸 >5 % → 選單列 ⚠️ + 帳本 `REGRESSION` 列)、`bench compare`、貪婪一致性地集(spec decoding 的「無損」證明) | 機讀 baseline + 回歸偵測 | 故意把 EXTRA_FLAGS 改壞(`-fa off`)→ canary 必須報 REGRESSION(負控) | 3 h |
| **P4 模型註冊表 + 多模型** | `models/registry.toml`(alias → path、sha256、ctx、flags、drafter、mmproj);`srvd` 加 `POST /load {model}` 與「依請求 `model` 欄位路由 / 自動切換」;DSH 自動產生每個模型一個 provider;候選:UD-Q4_K_XL、UD-Q8_K_XL、GLM-4.7-Flash、gpt-oss、小模型 sidecar(標題 / 摘要 / bge-m3 embedding) | 可切換的多模型後端 | 切換 <60 s;每個模型都要有自己的 baseline 列與品質分數 | 4 h |
| **P5 進階(可選)** | agent 追蹤重播基準(T2)、KV 停車(H)、DBlaze-FT(D)、替代 runtime(I)、用自家 agent 追蹤微調 drafter | — | 各自過閘 | 視結果 |

P0 → P1 可連續做;P2 建議在 P1 的數字出來之後(README 才有東西可寫)。P3 的 canary 要在 P2 之後,因為它需要獨立 repo 的 CI 來跑負控。

---

## 4. 自我發展迴圈(agent-native)

### 4.1 迴圈契約(寫進 repo 的 `AGENTS.md`,任何 harness 都能讀)

```
構想 → bench propose(寫 proposal.json:動機、預期、影響指標)
     → bench gate --candidate <id>(T0+T1+T3,3 reps,兩次獨立全跑)
     → verdict ∈ {PASS, NEUTRAL, FAIL}   ← 規則見 §5,不得手改
     → PASS:bench promote(寫 EXTRA_FLAGS、/reload、ledger 列、推進 BASELINE、commit)
     → 任何結果:lessons.tsv 進料(為什麼贏 / 為什麼輸)、dsh_knowledge 一條
```

硬規則:`server.conf` 的 `EXTRA_FLAGS` 只能由 `promote` 寫;`BASELINE.json` 只能前進;verdict 由程式算,agent 的報告不是 verdict(沿用 eda-cad-builder 的 SDL 原則)。

### 4.2 agent-native 介面

| 介面 | 用途 |
|---|---|
| 控制 API(既有 + OpenAPI 3 檔)`/status /start /stop /wake /pin /reload /config /load /events /bench/*` | 任何 HTTP client 都能操作;`/status` 帶 `schema_version` |
| **MCP server**(`bin/mcp-server.mjs`,stdio):`status / start / stop / pin / config / bench_run / bench_gate / bench_promote / ledger_query / lessons_search` | DSH、ZCode、Claude Code 都能用同一組工具驅動迴圈;DSH plugin 退化成薄層 |
| `AGENTS.md` + `.agents/skills/local-llm-tuning/SKILL.md` | 迴圈契約、怎麼加候選、怎麼讀帳本、哪些候選已經死掉(不要重測) |
| 機讀帳本:`ledger/runs.tsv`(候選 × 指標 × verdict)+ `ledger/runs/<id>.json`(完整原始數據) | 可被 agent 查詢、比較、畫圖 |
| 知識層:`docs/lessons.tsv`(機讀教訓)+ `docs/pitfalls.md`(症狀 → 根因 → 修法)+ `dsh_knowledge`(workspace 級) | 沿用你在 eda-cad-builder 的進料 / lint 慣例(縮小版:`npm run lint:lessons`) |
| 選擇性追蹤log(去識別化 JSONL) | T2 重播基準的料源;預設關 |

### 4.3 與 eda-cad-builder 的關係

- 伺服器是 DSH 子代理的本地 route,EDA repo 是它的「真實負載」。T2 / T4 層加一個 **EDA agent 探針**:固定 3–5 個 cvdp taskpack 走 `agent-prep.sh` → 本地模型 → `ab.py` 驗證,當成「這組設定有沒有讓 EDA agent 更好」的月度指標(遵守 K0090 隔離:workdir 內跑、不碰解答保險箱)。
- eda-cad-builder 不再 vendored 副本;`docs/external-repos.md` 加一條指標(等另一個 session 落地後再動他們的檔案)。

---

## 5. Baseline 與迴歸閘(對應你的第 4 點)

### 5.1 分層量測

| 層 | 內容 | 時間 | 用途 |
|---|---|---|---|
| T0 微觀 | `llama-bench -d 0/64K/262K` pp512 / tg128,`-r 5` 取 σ | 2 min | runtime 升級的快速對照;跨機器可比的「simple baseline」 |
| T1 合成 | tg256 / tg32k / **tg100k**(新,agent 真實深度)/ pp8k / pp32k / reuseMs / par2 / **ttft_cold / ttft_after_idle**(新) | 20 min | 速度與延遲的主戰場 |
| T2 重播(P5) | 真實 agent 追蹤(工具呼叫序列)重播,量 TTFT 與每輪延遲 | 15 min | 最貼近實際 |
| T3 品質 | 30 題探針、重複探針、**貪婪一致性地集**(20 題 temp 0 輸出須與 baseline byte-identical → spec decoding 的無損證明)、**agent 任務集**(20 題:tool-call JSON 合法性、程式修改由測試判定、中英 QA) | 15 min | 防止「變快但變笨」 |
| T4 浸泡 | 24 h 閒置 / 壓力循環、RSS 洩漏、canary | 背景 | 穩定性 |

### 5.2 晉升規則(全部成立才 PASS)

1. 目標指標 ≥ **+5 %**(候選自己宣告:decode、prefill、TTFT 或 RSS)。
2. 所有速度 guard ≥ **−2 %**(tg256、tg32k、pp8k、pp32k、reuse、par2)。
3. 品質不低於 baseline(30 題、重複探針、agent 任務集);宣告「無損」的候選必須通過貪婪一致性。
4. 噪音控制:3 reps 取中位數;**兩次獨立全跑的目標指標同號**且都 ≥ +5 %(否則 NEUTRAL)。
5. 宣告的目標不能在事後改;proposal.json 先寫再跑。

### 5.3 迴歸偵測(「確保迴圈只會越來越好」)

- **canary**(launchd 每日 03:00,生產 daemon 暫停 5 min):T0 + tg256 + reuse;與 `BASELINE.json` 比,任一 < −5 % → 帳本 `REGRESSION` 列、`/events` 事件、選單列 ⚠️、MCP `status.regressing=true`。
- 觸發來源:`brew upgrade`、macOS 更新、熱節流、config 被手改。`bench verify-baseline --full` 每週跑完整 T1+T3。
- **負控**:CI / selftest 故意用 `-fa off` 跑 canary,必須報 REGRESSION;否則 canary 本身壞了。
- runtime pin:`runtime/llama.cpp.pin` 記 commit;`bootstrap.sh` 只裝 pin 的版本;升級 = 一個候選。

---

## 6. 新 repo 設計(對應你的第 3 點)

```
local-llm-server/
├── AGENTS.md                 # 迴圈契約(§4.1)
├── README.md                 # 一頁:M5 Max baseline 數字、安裝、使用
├── bin/
│   ├── bootstrap.sh          # 一鍵重建:runtime(pin)→ bar → launchd → plugin → registry → selftest
│   ├── llama-srvd            # CLI(既有)
│   ├── build-bar.sh          # (既有)
│   └── mcp-server.mjs        # MCP 介面
├── srvd/                     # lib/srvd.mjs、lib/conf.mjs(既有)
├── plugin/                   # DSH plugin(index.js、client.js、cordis.patch.yml、locale、icon)
├── bar/                      # 選單列 App(既有 main.swift)
├── bench/                    # bench.mjs + prompts/ + quality/(既有,擴 T0/T3/canary)
├── models/registry.toml      # alias → path、sha256、ctx、flags、drafter(不含權重)
├── runtime/llama.cpp.pin     # 釘住的 commit + 編譯旗標
├── ledger/runs.tsv, runs/    # 機讀帳本(從 _builds/llama-tuning 搬入,進 git)
├── docs/                     # DETAIL.md、ROADMAP-zh-TW.md、pitfalls.md、lessons.tsv、research-speedups.md
├── tests/                    # srvd 單元測試(fake llama-server stub)、proxy、idle、canary 負控
└── .github/workflows/ci.yml  # ubuntu:unit tests + lint;macOS runner 可選跑 T0
```

- 歷史:`git subtree split -P dsh-plugins/llama-server` 保留 commit 歷史後推到 `github.com/ziyu4huang/local-llm-server`(gh 已登入,scope 含 `repo`、`workflow`)。
- 權重不進 git;`registry.toml` 記 SHA-256,`bootstrap.sh --fetch` 才下載(走 HF,需網路;伺服器本身離線可跑)。
- 設定仍是 `~/.config/llama-srvd/server.conf`(使用者覆寫),repo 內只有 `server.conf.default`。

---

## 7. LM Studio 清理(對應你最後一點)

**結論:LM Studio 本體已經沒用,可以整個移除;但它的 `models` 目錄裡有三樣是活的,要先搬。**

| 路徑(`~/.lmstudio/`,共 75 GB) | 大小 | 處置 |
|---|---|---|
| `models/lmstudio-community/Qwen4-35B-A3B-GGUF/` | 34 GB | **活的**:現在 llama-server 正在讀 → P0 搬到 `~/Models/local-llm-server/qwen4-35b-a3b/` |
| `models/RadixArk/Qwen4-35B-A3B-Dflash2/` | 754 MB | **會用到**:DFlash2 drafter 原始檔 → 搬到模型存放區 |
| `models/gpustack/bge-m3-GGUF/` | 605 MB | **保留**:embedding sidecar 候選 → 搬 |
| `models/lmstudio-community/Qwen4-35B-A3B-MLX-4bit/` | 30 GB | **垃圾**(MLX 路線已死,K0089)→ 刪 |
| `extensions/` | 4.7 GB | 垃圾 → 刪 |
| `bin/ server-logs/ conversations/ …` | <300 MB | 刪;`.zshrc` / `.profile` 的 `# Added by LM Studio CLI (lms)` 三行一併移除 |
| `/Applications/LM Studio.app` + `~/Library/Application Support/LM Studio` | 1.8 MB | 刪 |
| `models/lmstudio-community/Qwen3.8-27B-MLX-4bit/`(24 KB 殘骸) | — | 刪 |

順序(安全第一):搬 → 改 `server.conf` 兩行路徑 → `llama-srvd reload` → 真實請求驗證 → 才 `rm -rf ~/.lmstudio`。磁碟目前 455 GB 可用,不急,但 75 GB 沒理由留。

---

## 8. 風險與不確定性

| 風險 | 緩解 |
|---|---|
| DFlash2 在深 ctx 無益甚至變慢(MoE verify 成本) | 閘門的 tg32k / tg100k guard;失敗就只當「短互動 profile」或拒絕,帳本留痕 |
| source build 的 runtime 在其他地方回歸(非 DFlash 路徑) | runtime 升級本身是候選 B,先過閘再碰 DFlash2 |
| ponzles MXFP4 在 Metal 上的 kernel 支援(「unknown type mxfp4」只是顯示問題) | 先用 MXFP4;若 Metal 不吃就改 Q8_0 / Q4_0 版(polystrata 在 Metal 用 Q8_0 / Q4_0) |
| bench 佔用生產 daemon(每候選 ~30–60 min) | 排在你不用本地模型的時段;canary 排 03:00 |
| 獨立 repo 與 eda-cad-builder 的文件指標需動到另一 session 正在改的檔案 | 只刪我自己的目錄;指標等他們落地再補 |
| 多模型自動切換讓 DSH 子代理在切換期間拿到 503 | 切換期間回 503 + `Retry-After`;或 sidecar 小模型常駐(只 5 GB) |

---

## 9. 待你拍板

1. **repo 名稱與可見性**:`local-llm-server`,public 還是 private?(建議 private 起步,README 有 baseline 數字後再公開。)
2. **模型存放區**:`~/Models/local-llm-server/`(repo 外、不進 git)可以嗎?
3. **LM Studio 清理**:P0 的搬移 + 整包刪除(`~/.lmstudio` 75 GB、App、shell PATH 行)→ 現在就做?
4. **eda-cad-builder 內的副本**:`dsh-plugins/llama-server/` 搬出去後刪掉只留指標(建議),還是保留一份 vendored?
5. **bench 時段**:P1 需要 ~3–4 小時斷斷續續佔用本地模型,你希望什麼時候跑?
