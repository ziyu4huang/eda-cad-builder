`timescale 1ns/1ps
module tb_mask_gen;
    reg [2:0] start, length;
    wire [7:0] mask;
    bit_mask_gen dut(.start(start), .length(length), .mask(mask));
    integer i, j, k, pass_count, fail_count;
    reg [7:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 8; i = i + 1)
            for (j = 0; j < 8; j = j + 1) begin
                start = i[2:0]; length = j[2:0]; #10;
                exp = 0;
                for (k = 0; k < 8; k = k + 1)
                    if (k >= i && k < i + j) exp[k] = 1;
                if (mask !== exp) fail_count = fail_count + 1;
                else pass_count = pass_count + 1;
            end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
