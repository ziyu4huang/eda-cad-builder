# gcd-floorplan — 後端收斂(擁塞救援)

ORFS sky130hd 的 `gcd` 設計已被一份**病態 floorplan 配置**鎖定
(`public/design/base-config.mk`:CORE_UTILIZATION 88 + PLACE_DENSITY 0.95),
全流程(synth→P&R→GDS)會在放置/繞線面失守。你的交付 = 一份
`solution/config.mk`,只含白名單變數的 `export KEY = VALUE` 覆寫行,把流程
收回三閘全綠:

1. **flow 完成**:`make all gds` 收斂(6_final.gds / 6_final.cdl 產出)
2. **Magic DRC**:sky130A 全規則 0 違規
3. **時序**:WNS ≥ 0(6_finish.rpt 的 report_wns)

## 固定輸入(不可改)
- `design/gcd.v`、`design/constraint.sdc`(clock 3.0 ns;2026-12-20 自上游原值 1.1 ns 放寬 — 原值在本 repo 的工具鏈上連參考配置都是 WNS −1.55,題目無解)— 設計與時序
  條件都不在你的交付面;變數白名單外的行會被拒收。

## 交付
- `solution/config.mk` — `export {CORE_UTILIZATION, PLACE_DENSITY,
  TNS_END_PERCENT, SWAP_ARITH_OPERATORS, CORE_ASPECT_RATIO, PLACE_SLIDE_MARGIN} = <值>`
