`timescale 1ns/1ps

module tb_spread_bits;
    reg [3:0] data;
    wire [7:0] result;

    spread_bits uut (
        .data(data),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [3:0] in_data;
        input [7:0] expected;
        begin
            test_num = test_num + 1;
            data = in_data; #10;
            if (result === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: spread(%04b) = %08b (0x%02h)", test_num, in_data, result, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: spread(%04b) = %08b (0x%02h), expected %08b (0x%02h)", test_num, in_data, result, result, expected, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Spread Bits...");

        // Test all 16 input values
        // Test 1: 0000 -> 00000000
        check(4'b0000, 8'b00000000);

        // Test 2: 0001 -> 00000010
        check(4'b0001, 8'b00000010);

        // Test 3: 0010 -> 00001000
        check(4'b0010, 8'b00001000);

        // Test 4: 0011 -> 00001010
        check(4'b0011, 8'b00001010);

        // Test 5: 0100 -> 00100000
        check(4'b0100, 8'b00100000);

        // Test 6: 0101 -> 00100010
        check(4'b0101, 8'b00100010);

        // Test 7: 0110 -> 00101000
        check(4'b0110, 8'b00101000);

        // Test 8: 0111 -> 00101010
        check(4'b0111, 8'b00101010);

        // Test 9: 1000 -> 10000000
        check(4'b1000, 8'b10000000);

        // Test 10: 1001 -> 10000010
        check(4'b1001, 8'b10000010);

        // Test 11: 1010 -> 10001000
        check(4'b1010, 8'b10001000);

        // Test 12: 1011 -> 10001010
        check(4'b1011, 8'b10001010);

        // Test 13: 1100 -> 10100000
        check(4'b1100, 8'b10100000);

        // Test 14: 1101 -> 10100010
        check(4'b1101, 8'b10100010);

        // Test 15: 1110 -> 10101000
        check(4'b1110, 8'b10101000);

        // Test 16: 1111 -> 10101010
        check(4'b1111, 8'b10101010);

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
