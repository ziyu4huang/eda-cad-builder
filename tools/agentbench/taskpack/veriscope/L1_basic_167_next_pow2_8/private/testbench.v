`timescale 1ns/1ps

module tb_next_pow2_8;
    reg [7:0] data;
    wire [8:0] result;

    // Instantiate the module under test
    next_pow2_8 uut (
        .data(data),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing next_pow2_8...");

        // Test 1: data=0 -> 1
        data = 8'd0; #10;
        if (result === 9'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=0, expected result=1, got result=%0d", result);
        end

        // Test 2: data=1 -> 1
        data = 8'd1; #10;
        if (result === 9'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=1, expected result=1, got result=%0d", result);
        end

        // Test 3: data=2 -> 2
        data = 8'd2; #10;
        if (result === 9'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=2, expected result=2, got result=%0d", result);
        end

        // Test 4: data=3 -> 4
        data = 8'd3; #10;
        if (result === 9'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=3, expected result=4, got result=%0d", result);
        end

        // Test 5: data=4 -> 4
        data = 8'd4; #10;
        if (result === 9'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=4, expected result=4, got result=%0d", result);
        end

        // Test 6: data=5 -> 8
        data = 8'd5; #10;
        if (result === 9'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=5, expected result=8, got result=%0d", result);
        end

        // Test 7: data=7 -> 8
        data = 8'd7; #10;
        if (result === 9'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=7, expected result=8, got result=%0d", result);
        end

        // Test 8: data=8 -> 8
        data = 8'd8; #10;
        if (result === 9'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=8, expected result=8, got result=%0d", result);
        end

        // Test 9: data=9 -> 16
        data = 8'd9; #10;
        if (result === 9'd16) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=9, expected result=16, got result=%0d", result);
        end

        // Test 10: data=16 -> 16
        data = 8'd16; #10;
        if (result === 9'd16) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=16, expected result=16, got result=%0d", result);
        end

        // Test 11: data=17 -> 32
        data = 8'd17; #10;
        if (result === 9'd32) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=17, expected result=32, got result=%0d", result);
        end

        // Test 12: data=32 -> 32
        data = 8'd32; #10;
        if (result === 9'd32) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=32, expected result=32, got result=%0d", result);
        end

        // Test 13: data=33 -> 64
        data = 8'd33; #10;
        if (result === 9'd64) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=33, expected result=64, got result=%0d", result);
        end

        // Test 14: data=64 -> 64
        data = 8'd64; #10;
        if (result === 9'd64) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=64, expected result=64, got result=%0d", result);
        end

        // Test 15: data=65 -> 128
        data = 8'd65; #10;
        if (result === 9'd128) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=65, expected result=128, got result=%0d", result);
        end

        // Test 16: data=128 -> 128
        data = 8'd128; #10;
        if (result === 9'd128) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=128, expected result=128, got result=%0d", result);
        end

        // Test 17: data=129 -> 256
        data = 8'd129; #10;
        if (result === 9'd256) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=129, expected result=256, got result=%0d", result);
        end

        // Test 18: data=255 -> 256
        data = 8'd255; #10;
        if (result === 9'd256) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=255, expected result=256, got result=%0d", result);
        end

        // Test 19: data=200 -> 256
        data = 8'd200; #10;
        if (result === 9'd256) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=200, expected result=256, got result=%0d", result);
        end

        // Test 20: data=6 -> 8
        data = 8'd6; #10;
        if (result === 9'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=6, expected result=8, got result=%0d", result);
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
