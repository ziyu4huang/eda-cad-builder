// selftest:已知正確解(harness 自檢用;不是題目解答範本)
`timescale 1ns/1ps
`default_nettype none
module sum1to5(
    input  wire [3:0] n,
    output reg  [7:0] y
);
    integer i;
    always @* begin
        y = 8'd0;
        for (i = 1; i <= n; i = i + 1)
            y = y + i[7:0];
    end
endmodule
