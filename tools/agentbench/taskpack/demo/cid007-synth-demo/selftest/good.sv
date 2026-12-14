// cid007-synth demo good 解:先選再暫存(8 FF)、拿掉鏡像一級(y_mirror = y 的組合鏡像)
// → cells / wires 皆下降(≥ judge 的 10% 門檻)→ cid007-synth PASS
module demo_area (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [7:0] a,
    input  wire [7:0] b,
    input  wire       sel,
    output wire [7:0] y,
    output wire [7:0] y_mirror
);
    reg [7:0] ry;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) ry <= 8'd0;
        else        ry <= sel ? a : b;
    end
    assign y        = ry;
    assign y_mirror = ry;
endmodule
