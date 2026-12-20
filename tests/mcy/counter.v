// mcy regression:8 位計數器(突變目標)
module counter(
    input  clk,
    input  rst,
    output reg [7:0] count
);

    initial count = 8'd0;

    always @(posedge clk)
        count <= rst ? 8'd0 : count + 8'd1;

endmodule
