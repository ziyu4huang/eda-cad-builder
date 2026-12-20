module tb_alu_8bit;
    reg [7:0] a, b;
    reg [1:0] op;
    wire [7:0] result;
    wire zero;
    alu_8bit uut(.a(a), .b(b), .op(op), .result(result), .zero(zero));
    integer pass = 0, fail = 0;
    initial begin
        a = 8'h05; b = 8'h03;
        op = 2'b00; #10; if (result === 8'h08) pass++; else fail++;
        op = 2'b01; #10; if (result === 8'h02) pass++; else fail++;
        op = 2'b10; #10; if (result === 8'h01) pass++; else fail++;
        op = 2'b11; #10; if (result === 8'h07) pass++; else fail++;
        a = 8'h00; b = 8'h00; op = 2'b00; #10;
        if (zero) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
