// cid007-synth demo bad 解:與起點設計同邏輯(只改排版 / 註解)→ stats 與 before 相同
// = 無改善 → cid007-synth FAIL
module demo_area (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       sel,
    output wire [7:0] y,
    output wire [7:0] y_mirror
);
    reg [7:0] ra, rb, ry, rm;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            ra <= 8'd0;
            rb <= 8'd0;
            ry <= 8'd0;
            rm <= 8'd0;
        end else begin
            ra <= a;
            rb <= b;
            ry <= sel ? ra : rb;
            rm <= ry;
        end
    end
    assign y        = ry;
    assign y_mirror = rm;
endmodule
