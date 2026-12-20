// cid007-synth demo 起點設計(= private/face/before 快照;面積最佳化題的「未改善」版):
// a / b 先各自進一級暫存(16 FF)、選擇後又鏡像一級(8 FF);y_mirror = y 的再一拍。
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
