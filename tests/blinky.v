// 端到端驗證用:iCE40UP5K LED blinker
module blinky (
    input  wire clk,
    output wire led
);
    reg [24:0] count = 25'd0;
    always @(posedge clk) count <= count + 25'd1;
    assign led = count[23];
endmodule
