`timescale 1ns/1ps

module tb_bit_reverse_16;
    reg [15:0] data;
    wire [15:0] reversed;

    bit_reverse_16 uut (
        .data(data),
        .reversed(reversed)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [15:0] in_data;
        input [15:0] expected;
        begin
            test_num = test_num + 1;
            data = in_data; #10;
            if (reversed === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: reverse(0x%04h) = 0x%04h", test_num, in_data, reversed);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: reverse(0x%04h) = 0x%04h, expected 0x%04h", test_num, in_data, reversed, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit Bit Reversal...");

        // All zeros / all ones
        check(16'h0000, 16'h0000);
        check(16'hFFFF, 16'hFFFF);

        // Single bit positions
        check(16'h0001, 16'h8000);  // bit 0 -> bit 15
        check(16'h0002, 16'h4000);  // bit 1 -> bit 14
        check(16'h0004, 16'h2000);  // bit 2 -> bit 13
        check(16'h0080, 16'h0100);  // bit 7 -> bit 8
        check(16'h0100, 16'h0080);  // bit 8 -> bit 7
        check(16'h4000, 16'h0002);  // bit 14 -> bit 1
        check(16'h8000, 16'h0001);  // bit 15 -> bit 0

        // Byte patterns
        check(16'h00FF, 16'hFF00);
        check(16'hFF00, 16'h00FF);

        // Alternating patterns
        check(16'hAAAA, 16'h5555);
        check(16'h5555, 16'hAAAA);

        // Nibble patterns
        check(16'hF0F0, 16'h0F0F);
        check(16'h0F0F, 16'hF0F0);

        // Palindromes (should equal themselves)
        check(16'h8001, 16'h8001);
        check(16'hC3C3, 16'hC3C3);

        // Known computed values
        check(16'h1234, 16'h2C48);  // 0001_0010_0011_0100 -> 0010_1100_0100_1000
        check(16'hDEAD, 16'hB57B);  // 1101_1110_1010_1101 -> 1011_0101_0111_1011
        check(16'hBEEF, 16'hF77D);  // 1011_1110_1110_1111 -> 1111_0111_0111_1101
        check(16'hABCD, 16'hB3D5);  // 1010_1011_1100_1101 -> 1011_0011_1101_0101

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
