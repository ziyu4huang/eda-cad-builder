# 交付契約(本 repo 的 taskpack 包裝;題目內容見同目錄的原始任務檔)

- 把**完整的模組**寫到 `solution/design.v`,頂層模組名稱必須是 `SDP_X_X_trt_core_cfg_mul_shift_value_rsc_triosy_obj_cfg_mul_shift_value_rsc_triosy_wait_ctrl`(連同它需要的所有子模組 / 套件)。
- 原始任務檔(TASK.md, design.v, specification.md)裡若寫到別的輸出路徑或檔名,**以本檔為準**:評分只讀 `solution/design.v`。
- 評分 = 與隱藏參考設計做 formal 等價檢查(上游官方評分器,Yosys);等價才通過。
- 編譯 / 模擬工具在 PATH(yosys、iverilog、verilator);可以先自測再交付。
