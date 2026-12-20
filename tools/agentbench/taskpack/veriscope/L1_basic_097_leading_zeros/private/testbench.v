`timescale 1ns/1ps
module tb_lzc;
    reg [15:0] data;
    wire [4:0] count;
    leading_zeros dut(.data(data), .count(count));
    integer i, j, pass_count, fail_count;
    reg [4:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        // Test zero
        data = 0; #10;
        if (count !== 5'd16) fail_count = fail_count + 1;
        else pass_count = pass_count + 1;
        // Test each bit position
        for (i = 0; i < 16; i = i + 1) begin
            data = (1 << i); #10;
            exp = 15 - i;
            if (count !== exp) fail_count = fail_count + 1;
            else pass_count = pass_count + 1;
        end
        // Random tests
        for (i = 0; i < 83; i = i + 1) begin
            data = $random; #10;
            exp = 16;
            for (j = 15; j >= 0; j = j - 1)
                if (data[j] && exp == 16) exp = 15 - j;
            if (count !== exp) fail_count = fail_count + 1;
            else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
