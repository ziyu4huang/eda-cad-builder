// cocotb2 demo good 解:8-bit 計數器(TB 斷言 1..5)
`timescale 1ns/1ps
module demo_counter (
    input  wire       clk,
    input  wire       rst_n,
    output wire [7:0] count
);
    reg [7:0] cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) cnt <= 8'd0;
        else        cnt <= cnt + 8'd1;
    end
    assign count = cnt;
endmodule
