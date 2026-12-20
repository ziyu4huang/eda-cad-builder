// cid007-lint demo good 解:verilator --lint-only -Wall 乾淨的 8-bit 致能計數器
module demo_lint (
    input  wire       clk,
    input  wire       rst_n,
    input  wire       en,
    output wire [7:0] count
);
    reg [7:0] cnt;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) cnt <= 8'd0;
        else if (en) cnt <= cnt + 8'd1;
    end
    assign count = cnt;
endmodule
