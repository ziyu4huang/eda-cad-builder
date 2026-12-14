// cid007-lint demo bad 解:寬度截斷(WIDTHTRUNC — 10 bit 指給 8 bit)→ verilator rc≠0
// → cid007-lint FAIL
module demo_lint (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output wire [7:0] count
);
    reg  [7:0]  cnt;
    wire [9:0]  wide;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) cnt <= 8'd0;
        else if (en) cnt <= cnt + 8'd1;
    end
    assign wide  = cnt + 10'd3;
    assign count = wide;
endmodule
