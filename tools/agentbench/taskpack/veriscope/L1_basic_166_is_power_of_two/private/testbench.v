`timescale 1ns/1ps

module tb_is_power_of_two;
    reg [7:0] data;
    wire result;

    // Instantiate the module under test
    is_power_of_two uut (
        .data(data),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing is_power_of_two...");

        // Test 1: data=0 -> 0 (zero is not a power of two)
        data = 8'd0; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=0, expected result=0, got result=%0d", result);
        end

        // Test 2: data=1 -> 1 (2^0)
        data = 8'd1; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=1, expected result=1, got result=%0d", result);
        end

        // Test 3: data=2 -> 1 (2^1)
        data = 8'd2; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=2, expected result=1, got result=%0d", result);
        end

        // Test 4: data=4 -> 1 (2^2)
        data = 8'd4; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=4, expected result=1, got result=%0d", result);
        end

        // Test 5: data=8 -> 1 (2^3)
        data = 8'd8; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=8, expected result=1, got result=%0d", result);
        end

        // Test 6: data=16 -> 1 (2^4)
        data = 8'd16; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=16, expected result=1, got result=%0d", result);
        end

        // Test 7: data=32 -> 1 (2^5)
        data = 8'd32; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=32, expected result=1, got result=%0d", result);
        end

        // Test 8: data=64 -> 1 (2^6)
        data = 8'd64; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=64, expected result=1, got result=%0d", result);
        end

        // Test 9: data=128 -> 1 (2^7)
        data = 8'd128; #10;
        if (result === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=128, expected result=1, got result=%0d", result);
        end

        // Test 10: data=3 -> 0 (0b11, two bits set)
        data = 8'd3; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=3, expected result=0, got result=%0d", result);
        end

        // Test 11: data=5 -> 0 (0b101)
        data = 8'd5; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=5, expected result=0, got result=%0d", result);
        end

        // Test 12: data=6 -> 0 (0b110)
        data = 8'd6; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=6, expected result=0, got result=%0d", result);
        end

        // Test 13: data=7 -> 0 (0b111)
        data = 8'd7; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=7, expected result=0, got result=%0d", result);
        end

        // Test 14: data=255 -> 0 (all bits set)
        data = 8'd255; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=255, expected result=0, got result=%0d", result);
        end

        // Test 15: data=127 -> 0 (0b01111111)
        data = 8'd127; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=127, expected result=0, got result=%0d", result);
        end

        // Test 16: data=9 -> 0 (0b1001)
        data = 8'd9; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=9, expected result=0, got result=%0d", result);
        end

        // Test 17: data=10 -> 0 (0b1010)
        data = 8'd10; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=10, expected result=0, got result=%0d", result);
        end

        // Test 18: data=15 -> 0 (0b1111)
        data = 8'd15; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=15, expected result=0, got result=%0d", result);
        end

        // Test 19: data=192 -> 0 (0b11000000)
        data = 8'd192; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=192, expected result=0, got result=%0d", result);
        end

        // Test 20: data=48 -> 0 (0b00110000)
        data = 8'd48; #10;
        if (result === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=48, expected result=0, got result=%0d", result);
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
