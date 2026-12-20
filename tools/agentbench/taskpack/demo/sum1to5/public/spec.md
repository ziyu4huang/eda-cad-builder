# sum1to5 — 任務規格(agent 唯一可見輸入)

寫一個 Verilog-2005 模組(``timescale` 自選):

```verilog
module sum1to5(
    input  wire [3:0] n,
    output reg  [7:0] y
);
```

語意:`y = 1 + 2 + … + n`(整數和);`n = 0` 時 `y = 0`。
測試會檢查 n ∈ {0, 1, 5, 9, 15}(y = 0 / 1 / 15 / 45 / 120)。

把你的模組放到 `solution/`(任何 `.v` 檔名皆可)。
