`timescale 1ns/1ps
module tb_bit_extract;
    reg [15:0] data;
    reg [3:0] start, length;
    wire [15:0] extracted;
    bit_extract dut(.data(data), .start(start), .length(length), .extracted(extracted));
    integer i, j, pass_count, fail_count;
    reg [15:0] exp;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 100; i = i + 1) begin
            data = $random; start = $random % 12; length = $random % 8 + 1; #10;
            exp = (data >> start) & ((1 << length) - 1);
            if (extracted !== exp) begin
                fail_count = fail_count + 1;
            end else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
