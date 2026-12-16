`timescale 1ns/1ps

module tb_rotate_right_16;
    reg [15:0] data;
    reg [3:0] n;
    wire [15:0] result;

    rotate_right_16 uut (
        .data(data),
        .n(n),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [15:0] in_data;
        input [3:0] in_n;
        input [15:0] expected;
        begin
            test_num = test_num + 1;
            data = in_data; n = in_n; #10;
            if (result === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: rotate_right(0x%04h, %0d) = 0x%04h", test_num, in_data, in_n, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: rotate_right(0x%04h, %0d) = 0x%04h, expected 0x%04h", test_num, in_data, in_n, result, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit Rotate Right...");

        // 0x0001 rotated right by 0-4
        // Test 1: n=0, no rotation
        check(16'h0001, 4'd0, 16'h0001);

        // Test 2: n=1, bit 0 wraps to bit 15
        check(16'h0001, 4'd1, 16'h8000);

        // Test 3: n=2, bit 0 wraps to bit 14
        check(16'h0001, 4'd2, 16'h4000);

        // Test 4: n=3, bit 0 wraps to bit 13
        check(16'h0001, 4'd3, 16'h2000);

        // Test 5: n=4, bit 0 wraps to bit 12
        check(16'h0001, 4'd4, 16'h1000);

        // 0x8000 rotated right by 0-4
        // Test 6: n=0
        check(16'h8000, 4'd0, 16'h8000);

        // Test 7: n=1, bit 15 moves to bit 14
        check(16'h8000, 4'd1, 16'h4000);

        // Test 8: n=2
        check(16'h8000, 4'd2, 16'h2000);

        // Test 9: n=3
        check(16'h8000, 4'd3, 16'h1000);

        // Test 10: n=4
        check(16'h8000, 4'd4, 16'h0800);

        // 0xABCD rotated by various amounts
        // Test 11: n=0
        check(16'hABCD, 4'd0, 16'hABCD);

        // Test 12: n=4 -> rotate nibble: 0xDABC
        check(16'hABCD, 4'd4, 16'hDABC);

        // Test 13: n=8 -> swap bytes: 0xCDAB
        check(16'hABCD, 4'd8, 16'hCDAB);

        // Test 14: n=12 -> 0xBCDA
        check(16'hABCD, 4'd12, 16'hBCDA);

        // Edge cases
        // Test 15: All zeros, n=5
        check(16'h0000, 4'd5, 16'h0000);

        // Test 16: All ones, n=7
        check(16'hFFFF, 4'd7, 16'hFFFF);

        // Test 17: 0xF000 rotated right by 4 -> 0x0F00
        check(16'hF000, 4'd4, 16'h0F00);

        // Test 18: 0x00FF rotated right by 8 -> 0xFF00
        check(16'h00FF, 4'd8, 16'hFF00);

        // Test 19: 0x1234 rotated right by 1 -> 0x091A
        check(16'h1234, 4'd1, 16'h091A);

        // Test 20: 0xDEAD rotated right by 15 -> 0xBD5B
        check(16'hDEAD, 4'd15, 16'hBD5B);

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
