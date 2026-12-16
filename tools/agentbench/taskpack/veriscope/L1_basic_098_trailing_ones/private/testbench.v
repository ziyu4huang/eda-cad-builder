`timescale 1ns/1ps
module tb_trailing_ones;
    reg [15:0] data;
    wire [4:0] count;
    trailing_ones dut(.data(data), .count(count));
    integer i, j, pass_count, fail_count;
    reg [4:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        data = 0; #10;
        if (count !== 0) fail_count = fail_count + 1;
        else pass_count = pass_count + 1;
        data = 16'hFFFF; #10;
        if (count !== 16) fail_count = fail_count + 1;
        else pass_count = pass_count + 1;
        for (i = 0; i < 98; i = i + 1) begin
            data = $random; #10;
            exp = 0;
            for (j = 0; j < 16; j = j + 1)
                if (data[j]) exp = exp + 1; else j = 16;
            if (count !== exp) begin
                fail_count = fail_count + 1;
            end else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
