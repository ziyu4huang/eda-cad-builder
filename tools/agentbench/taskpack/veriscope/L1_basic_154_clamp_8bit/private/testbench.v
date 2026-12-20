`timescale 1ns/1ps

module tb_clamp_8bit;
    reg [7:0] value;
    reg [7:0] min_val;
    reg [7:0] max_val;
    wire [7:0] result;

    // Instantiate the module under test
    clamp_8bit uut (
        .value(value),
        .min_val(min_val),
        .max_val(max_val),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing clamp_8bit...");

        // Test 1: Value in range (middle)
        value = 8'd100; min_val = 8'd50; max_val = 8'd200; #10;
        if (result === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: val=%0d min=%0d max=%0d result=%0d (expected 100)", value, min_val, max_val, result);
        end

        // Test 2: Value below min
        value = 8'd10; min_val = 8'd50; max_val = 8'd200; #10;
        if (result === 8'd50) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: val=%0d min=%0d max=%0d result=%0d (expected 50)", value, min_val, max_val, result);
        end

        // Test 3: Value above max
        value = 8'd250; min_val = 8'd50; max_val = 8'd200; #10;
        if (result === 8'd200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: val=%0d min=%0d max=%0d result=%0d (expected 200)", value, min_val, max_val, result);
        end

        // Test 4: Value exactly at min boundary
        value = 8'd50; min_val = 8'd50; max_val = 8'd200; #10;
        if (result === 8'd50) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: val=%0d min=%0d max=%0d result=%0d (expected 50)", value, min_val, max_val, result);
        end

        // Test 5: Value exactly at max boundary
        value = 8'd200; min_val = 8'd50; max_val = 8'd200; #10;
        if (result === 8'd200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: val=%0d min=%0d max=%0d result=%0d (expected 200)", value, min_val, max_val, result);
        end

        // Test 6: min == max, value matches
        value = 8'd100; min_val = 8'd100; max_val = 8'd100; #10;
        if (result === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: val=%0d min=%0d max=%0d result=%0d (expected 100)", value, min_val, max_val, result);
        end

        // Test 7: min == max, value below
        value = 8'd50; min_val = 8'd100; max_val = 8'd100; #10;
        if (result === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: val=%0d min=%0d max=%0d result=%0d (expected 100)", value, min_val, max_val, result);
        end

        // Test 8: min == max, value above
        value = 8'd150; min_val = 8'd100; max_val = 8'd100; #10;
        if (result === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: val=%0d min=%0d max=%0d result=%0d (expected 100)", value, min_val, max_val, result);
        end

        // Test 9: Full range min=0, max=255, value always passes through
        value = 8'd0; min_val = 8'd0; max_val = 8'd255; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: val=%0d min=%0d max=%0d result=%0d (expected 0)", value, min_val, max_val, result);
        end

        // Test 10: Full range, value=128
        value = 8'd128; min_val = 8'd0; max_val = 8'd255; #10;
        if (result === 8'd128) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: val=%0d min=%0d max=%0d result=%0d (expected 128)", value, min_val, max_val, result);
        end

        // Test 11: Full range, value=255
        value = 8'd255; min_val = 8'd0; max_val = 8'd255; #10;
        if (result === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: val=%0d min=%0d max=%0d result=%0d (expected 255)", value, min_val, max_val, result);
        end

        // Test 12: Tight range, value just below
        value = 8'd99; min_val = 8'd100; max_val = 8'd110; #10;
        if (result === 8'd100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: val=%0d min=%0d max=%0d result=%0d (expected 100)", value, min_val, max_val, result);
        end

        // Test 13: Tight range, value just above
        value = 8'd111; min_val = 8'd100; max_val = 8'd110; #10;
        if (result === 8'd110) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: val=%0d min=%0d max=%0d result=%0d (expected 110)", value, min_val, max_val, result);
        end

        // Test 14: Tight range, value inside
        value = 8'd105; min_val = 8'd100; max_val = 8'd110; #10;
        if (result === 8'd105) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: val=%0d min=%0d max=%0d result=%0d (expected 105)", value, min_val, max_val, result);
        end

        // Test 15: value=0, min=10, max=20 (clamped to min)
        value = 8'd0; min_val = 8'd10; max_val = 8'd20; #10;
        if (result === 8'd10) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: val=%0d min=%0d max=%0d result=%0d (expected 10)", value, min_val, max_val, result);
        end

        // Test 16: value=255, min=10, max=20 (clamped to max)
        value = 8'd255; min_val = 8'd10; max_val = 8'd20; #10;
        if (result === 8'd20) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: val=%0d min=%0d max=%0d result=%0d (expected 20)", value, min_val, max_val, result);
        end

        // Test 17: min=0, max=0, value=0 (all zero)
        value = 8'd0; min_val = 8'd0; max_val = 8'd0; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 17: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: val=%0d min=%0d max=%0d result=%0d (expected 0)", value, min_val, max_val, result);
        end

        // Test 18: min=0, max=0, value=255 (clamped to 0)
        value = 8'd255; min_val = 8'd0; max_val = 8'd0; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 18: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: val=%0d min=%0d max=%0d result=%0d (expected 0)", value, min_val, max_val, result);
        end

        // Test 19: min=255, max=255, value=0 (clamped to 255)
        value = 8'd0; min_val = 8'd255; max_val = 8'd255; #10;
        if (result === 8'd255) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 19: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: val=%0d min=%0d max=%0d result=%0d (expected 255)", value, min_val, max_val, result);
        end

        // Test 20: value one below min
        value = 8'd79; min_val = 8'd80; max_val = 8'd160; #10;
        if (result === 8'd80) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 20: val=%0d min=%0d max=%0d result=%0d", value, min_val, max_val, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: val=%0d min=%0d max=%0d result=%0d (expected 80)", value, min_val, max_val, result);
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
