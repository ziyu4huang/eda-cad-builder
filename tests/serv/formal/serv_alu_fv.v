// SERV formal harness:serv_alu bool 路徑的組合性質(真 CPU 的 ALU 邏輯)
// o_rd = i_buf | (rd_sel[0]&result_add) | (rd_sel[1]&result_slt) | (rd_sel[2]&result_bool)
// 限制 i_buf=0、i_rd_sel=3'b100 → o_rd == result_bool(純組合,無 carry/compare 狀態)
`timescale 1ns/1ps
`default_nettype none
module serv_alu_fv(input clk);

    reg        i_en = 1'b0;
    reg        i_cnt0 = 1'b0;
    reg        i_sub = 1'b0;
    reg        i_cmp_eq = 1'b0;
    reg        i_cmp_sig = 1'b0;
    reg [1:0]  i_bool_op = 2'b00;
    reg [2:0]  i_rd_sel = 3'b100;
    reg        i_rs1 = 1'b0;
    reg        i_op_b = 1'b0;
    reg        i_buf = 1'b0;
    wire       o_cmp;
    wire       o_rd;

    serv_alu dut (
        .clk(clk), .i_en(i_en), .i_cnt0(i_cnt0), .o_cmp(o_cmp),
        .i_sub(i_sub), .i_bool_op(i_bool_op), .i_cmp_eq(i_cmp_eq),
        .i_cmp_sig(i_cmp_sig), .i_rd_sel(i_rd_sel),
        .i_rs1(i_rs1), .i_op_b(i_op_b), .i_buf(i_buf), .o_rd(o_rd));

`ifdef FORMAL
    // 限制在 bool 路徑(rd_sel=100 且 buf=0 → o_rd 即 result_bool)
    always @(*) begin
        assume (i_buf == 1'b0);
        assume (i_rd_sel == 3'b100);
    end

    always @(posedge clk) begin
        if (i_bool_op == 2'b00)
            assert (o_rd == (i_rs1 ^ i_op_b));   // XOR
        if (i_bool_op == 2'b01)
            assert (o_rd == 1'b0);               // shift 用 0(OR 進 i_buf)
        if (i_bool_op == 2'b10)
            assert (o_rd == (i_rs1 | i_op_b));   // OR
        if (i_bool_op == 2'b11)
            assert (o_rd == (i_rs1 & i_op_b));   // AND
    end
`endif

endmodule
