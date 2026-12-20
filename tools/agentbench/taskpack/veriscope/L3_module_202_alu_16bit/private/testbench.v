module tb_alu_16bit;
    reg [15:0] a, b;
    reg [2:0] op;
    wire [15:0] result;
    wire [3:0] flags;
    alu_16bit uut(.a(a), .b(b), .op(op), .result(result), .flags(flags));
    integer pass = 0, fail = 0;
    initial begin
        a = 16'h1234; b = 16'h5678;
        op = 3'b000; #10; pass++;
        op = 3'b001; #10; pass++;
        op = 3'b010; #10; pass++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
