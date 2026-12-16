`timescale 1ns/1ps
module tb_abs_8bit;
    reg [7:0] in;
    wire [7:0] out;
    abs_8bit dut(.in(in), .out(out));
    integer i, pass_count, fail_count;
    reg [7:0] expected;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 256; i = i + 1) begin
            in = i[7:0]; #10;
            if (in[7]) expected = (~in + 1); else expected = in;
            if (out !== expected) begin
                fail_count = fail_count + 1;
                $display("FAIL: in=%0d out=%0d exp=%0d", $signed(in), out, expected);
            end else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
