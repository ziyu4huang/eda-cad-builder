// ECP5 端到端測試設計:8 位 LED 計數器(pin 由 nextpnr 自由分配,
// 以 --lpf-allow-unconstrained 跑 — 重點是驗證 synth_ecp5 → PnR → ecppack 鏈)
module counter(
    input  clk,
    output reg [7:0] led
);

    initial led = 8'h00;

    always @(posedge clk)
        led <= led + 8'h01;

endmodule
