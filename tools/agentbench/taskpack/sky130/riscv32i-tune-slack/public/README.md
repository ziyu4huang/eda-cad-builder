# riscv32i flow 調優:把設置時序餘裕拉到 0.40 ns 以上

## 目標

在 **8.0 ns 時脈**(`design/constraint.sdc`,不可修改)下跑完 ORFS sky130hd 全流程,
同時滿足:

1. 流程跑完(`synth → floorplan → place → cts → route → finish`),繞線 DRC 違規 = 0;
2. 完成時的最差設置餘裕 **WS >= 0.40 ns**。

以 ORFS 預設值跑這個設計,WS 只有約 **0.24 ns** — 不合格。你要調整 flow 參數讓它過關。
本 repo 的工具鏈上已知存在合格配置。

## 交付

只交一個檔案:`solution/config.mk`。內容只能是下列形式的行(空行與 `#` 註解可):

```
export KEY = VALUE
```

- `KEY` 必須在下表的白名單內,`VALUE` 必須是**純數值**且在範圍內。
- 白名單外的變數、非 `export` 行、範圍外的值 = **invalid-config,直接 FAIL**(不跑 flow)。
- 沒寫到的變數維持上游預設;同一個 KEY 寫多次以最後一次為準。

## 可調參數(白名單)

| 變數 | 範圍 | 階段 | 作用 |
|---|---|---|---|
| `ABC_AREA` | 0–1 | synth | ABC 以面積為導向(預設 0 = 速度導向)|
| `ABC_CLOCK_PERIOD_IN_PS` | 0–20000 | synth | ABC 的目標時脈週期(ps)|
| `SYNTH_STRATEGY` | 0–3 | synth | Yosys / ABC 合成策略 |
| `CORE_UTILIZATION` | 20–75 | floorplan | 核心利用率目標(%)|
| `CORE_ASPECT_RATIO` | 0.5–2.5 | floorplan | 核心長寬比 |
| `PLACE_DENSITY_LB_ADDON` | 0–1 | place | 佈局密度下限加成 |
| `CELL_PAD_IN_SITES_GLOBAL_PLACEMENT` | 0–8 | place | 全域佈局時每個 cell 兩側各墊的 site 數 |
| `CELL_PAD_IN_SITES_DETAIL_PLACEMENT` | 0–8 | place | 細部佈局時的 padding |
| `GPL_TIMING_DRIVEN` | 0–1 | place | 全域佈局是否時序驅動 |
| `SKIP_GATE_CLONING` | 0–1 | place | 略過 gate cloning(緩衝複製)|
| `TNS_END_PERCENT` | 0–100 | place | 佈局修時序時 TNS 的收斂門檻(%)|
| `CTS_CLUSTER_SIZE` | 1–200 | cts | 時脈樹叢集大小上限 |
| `CTS_CLUSTER_DIAMETER` | 1–500 | cts | 時脈樹叢集直徑上限 |
| `CTS_BUF_DISTANCE` | 0–200 | cts | CTS 緩衝器間距 |

各變數的確切語義見 ORFS `flow/scripts/variables.yaml`(stage 安裝樹 `share/orfs/flow/`)。
時脈約束、設計 RTL、平台設定都**不在**交付面 — 放寬時脈不算過關。

## 怎麼在本機試跑

`design/riscv32i/` 是設計全文(ORFS `designs/src/riscv32i`,BSD-3-Clause;top module = `riscv`)。
你可以自己組一份 config 跑 `make finish`(`WORK_HOME` 指到暫存目錄),看 `logs/…/base/6_report.json`
的 `finish__timing__setup__ws` 與 `6_finish.rpt`。單次流程約 4–7 分鐘,請據此規劃嘗試次數。

## 評分

verifier(`orfs-tune`)組裝「上游設計 config + 題目 SDC + 你的覆寫」,在隔離目錄跑 `make finish`,
讀官方指標判定。成功行:`PASS orfs-tune objective=slack ws=<值> tns=<值> area=<值> …`。
流程沒跑完、有繞線違規、或 WS 不足都是 FAIL。
