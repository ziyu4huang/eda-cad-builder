`timescale 1ns/1ps

module tb_bit_reversal_8;

    reg [7:0] in;
    wire [7:0] out;

    bit_reversal_8 uut (
        .in(in),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] t_in;
        input [7:0] exp_out;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            in = t_in;
            #10;
            if (out === exp_out) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - in=%b out=%b(exp %b)",
                         test_num, test_desc, t_in, out, exp_out);
            end
        end
    endtask

    // Reference function for bit reversal
    function [7:0] reverse_bits;
        input [7:0] val;
        begin
            reverse_bits = {val[0], val[1], val[2], val[3], val[4], val[5], val[6], val[7]};
        end
    endfunction

    integer i;
    reg [7:0] test_val;

    initial begin
        $display("Testing 8-bit Bit Reversal...");

        // Specific test cases
        check(8'h00, 8'h00, "all zeros");
        check(8'hFF, 8'hFF, "all ones");
        check(8'h01, 8'h80, "LSB only");
        check(8'h80, 8'h01, "MSB only");
        check(8'h0F, 8'hF0, "low nibble");
        check(8'hF0, 8'h0F, "high nibble");
        check(8'hA5, 8'hA5, "A5 palindrome");
        check(8'h5A, 8'h5A, "5A palindrome");
        check(8'h55, 8'hAA, "alternating 01");
        check(8'hAA, 8'h55, "alternating 10");
        check(8'h12, 8'h48, "0x12");
        check(8'h48, 8'h12, "0x48");
        check(8'hC3, 8'hC3, "C3 palindrome");
        check(8'h3C, 8'h3C, "3C palindrome");
        check(8'hE0, 8'h07, "top 3 bits");
        check(8'h07, 8'hE0, "bottom 3 bits");
        check(8'h81, 8'h81, "81 palindrome");
        check(8'h18, 8'h18, "18 palindrome");
        check(8'hDE, 8'h7B, "0xDE");
        check(8'hAD, 8'hB5, "0xAD");

        // Exhaustive test for all 256 values
        for (i = 0; i < 256; i = i + 1) begin
            test_val = i[7:0];
            check(test_val, reverse_bits(test_val), "exhaustive");
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

endmodule
