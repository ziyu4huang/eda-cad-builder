`timescale 1ns/1ps
module tb_cla_4bit;
    reg [3:0] a, b;
    reg cin;
    wire [3:0] sum;
    wire cout;
    cla_4bit dut(.a(a), .b(b), .cin(cin), .sum(sum), .cout(cout));
    integer i, j, k, pass_count, fail_count;
    reg [4:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 16; i = i + 1)
            for (j = 0; j < 16; j = j + 1)
                for (k = 0; k < 2; k = k + 1) begin
                    a = i[3:0]; b = j[3:0]; cin = k[0]; #10;
                    exp = i + j + k;
                    if ({cout, sum} !== exp) fail_count = fail_count + 1;
                    else pass_count = pass_count + 1;
                end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
