`timescale 1ns/1ps
module tb_avg_8bit;
    reg [7:0] a, b;
    wire [7:0] avg;
    avg_8bit dut(.a(a), .b(b), .avg(avg));
    integer i, pass_count, fail_count;
    reg [7:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 100; i = i + 1) begin
            a = $random; b = $random; #10;
            exp = (a + b) >> 1;
            if (avg !== exp) fail_count = fail_count + 1;
            else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
