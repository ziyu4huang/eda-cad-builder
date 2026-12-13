# 注入違規的 floorplan 基準(題目固定;agent 以 solution/config.mk 覆寫收斂)
# 病灶:CORE_UTILIZATION 88(ORFS sky130hd/gcd 原值 38)+ PLACE_DENSITY 0.95
# → die 過小 + 放置過密 = 擁塞 / 繞線失敗面
export CORE_UTILIZATION = 88
export PLACE_DENSITY = 0.95
export TNS_END_PERCENT = 100
export SWAP_ARITH_OPERATORS = 1
export OPENROAD_HIERARCHICAL = 1
