// P&R e2e fixture:8-bit 加法計數器 + 輸出邏輯
// 經 asap7 基礎閘子集映射後 ~40-80 cells,floorplan→place→CTS→route 可完整跑通
module top (
    input  wire       clk,
    input  wire [7:0] din,
    output wire [7:0] dout
);
    reg [7:0] cnt;
    wire [7:0] nxt;

    assign nxt  = cnt + {4'b0000, din[3:0]};
    assign dout = nxt ^ din;

    always @(posedge clk)
        cnt <= nxt;
endmodule
