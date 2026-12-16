`timescale 1ns/1ps

module tb_bit_palindrome_8;
    reg [7:0] data;
    wire is_palindrome;

    bit_palindrome_8 uut (
        .data(data),
        .is_palindrome(is_palindrome)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] in_data;
        input expected;
        begin
            test_num = test_num + 1;
            data = in_data; #10;
            if (is_palindrome === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: data=0x%02h, is_palindrome=%0b", test_num, in_data, is_palindrome);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=0x%02h, is_palindrome=%0b, expected %0b", test_num, in_data, is_palindrome, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Bit Palindrome Check...");

        // Palindromes (should return 1)
        // Test 1: 0x00 = 00000000
        check(8'h00, 1'b1);

        // Test 2: 0xFF = 11111111
        check(8'hFF, 1'b1);

        // Test 3: 0x81 = 10000001
        check(8'h81, 1'b1);

        // Test 4: 0x42 = 01000010
        check(8'h42, 1'b1);

        // Test 5: 0x24 = 00100100
        check(8'h24, 1'b1);

        // Test 6: 0x18 = 00011000
        check(8'h18, 1'b1);

        // Test 7: 0xA5 = 10100101
        check(8'hA5, 1'b1);

        // Test 8: 0x5A = 01011010
        check(8'h5A, 1'b1);

        // Test 9: 0xDB = 11011011
        check(8'hDB, 1'b1);

        // Test 10: 0xBD = 10111101
        check(8'hBD, 1'b1);

        // Test 11: 0xC3 = 11000011
        check(8'hC3, 1'b1);

        // Test 12: 0x3C = 00111100
        check(8'h3C, 1'b1);

        // Test 13: 0xE7 = 11100111
        check(8'hE7, 1'b1);

        // Test 14: 0x7E = 01111110
        check(8'h7E, 1'b1);

        // Test 15: 0x99 = 10011001
        check(8'h99, 1'b1);

        // Non-palindromes (should return 0)
        // Test 16: 0x01 = 00000001
        check(8'h01, 1'b0);

        // Test 17: 0x80 = 10000000
        check(8'h80, 1'b0);

        // Test 18: 0xF0 = 11110000
        check(8'hF0, 1'b0);

        // Test 19: 0x0F = 00001111
        check(8'h0F, 1'b0);

        // Test 20: 0xAB = 10101011
        check(8'hAB, 1'b0);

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
