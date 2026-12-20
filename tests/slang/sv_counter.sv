// verify gate 用:slang 獨立 driver 的 elaboration 範例(SystemVerilog:logic 埠、
// always_ff、bit-stream 填充 '0)。slang --ast-json 必須輸出 elaboration 後的 instance。
module sv_counter (
    input  logic       clk,
    input  logic       rst_n,
    input  logic       en,
    output logic [7:0] cnt
);
    always_ff @(posedge clk or negedge rst_n) begin
        if (!rst_n) cnt <= '0;
        else if (en) cnt <= cnt + 8'd1;
    end
endmodule
