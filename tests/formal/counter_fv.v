// 形式驗證 smoke 設計:兩個同步 4 位計數器
// - 不變量 a == b:BMC 可證、歸納(induction)亦可證 → 適合 prove 模式
// - 由 initial 初始值出發 → BMC 深度內 count 有界
module counter_fv(input clk, input rst);

    reg [3:0] a;
    reg [3:0] b;

    initial a = 4'd0;
    initial b = 4'd0;

    always @(posedge clk) begin
        if (rst) begin
            a <= 4'd0;
            b <= 4'd0;
        end else begin
            a <= a + 4'd1;
            b <= b + 4'd1;
        end
    end

`ifdef FORMAL
    always @(posedge clk) begin
        assert (a == b);
    end
`endif

endmodule
