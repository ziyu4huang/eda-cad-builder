// cocotb e2e fixture:8-bit DUT 計數器(cocotb testbench 從 python 側驅動)
// timescale 必帶:iverilog 無此行時精度為 1s,cocotb Clock 的 ns 級 timer 無法表示
`timescale 1ns/1ps
module cocotb_counter (
    input  wire       clk,
    input  wire       rst_n,
    output wire [7:0] count
);
    reg [7:0] cnt;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            cnt <= 8'd0;
        else
            cnt <= cnt + 8'd1;
    end

    assign count = cnt;
endmodule
