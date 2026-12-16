`timescale 1ns/1ps
module tb_min_max_3;
    reg [7:0] a, b, c;
    wire [7:0] min, max;
    min_max_3 dut(.a(a), .b(b), .c(c), .min(min), .max(max));
    integer i, pass_count, fail_count;
    reg [7:0] exp_min, exp_max, t;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 100; i = i + 1) begin
            a = $random; b = $random; c = $random; #10;
            exp_min = a; exp_max = a;
            if (b < exp_min) exp_min = b;
            if (c < exp_min) exp_min = c;
            if (b > exp_max) exp_max = b;
            if (c > exp_max) exp_max = c;
            if (min !== exp_min || max !== exp_max) fail_count = fail_count + 1;
            else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
