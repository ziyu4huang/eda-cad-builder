// selftest:已知錯誤解(y = 2n ≠ 1+2+…+n)— 驗 harness 的 FAIL 路徑
`timescale 1ns/1ps
`default_nettype none
module sum1to5(
    input  wire [3:0] n,
    output reg  [7:0] y
);
    always @* y = {4'd0, n} * 2;
endmodule
