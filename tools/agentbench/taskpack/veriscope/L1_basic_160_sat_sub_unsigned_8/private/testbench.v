`timescale 1ns/1ps

module tb_sat_sub_unsigned_8;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] result;

    // Instantiate the module under test
    sat_sub_unsigned_8 uut (
        .a(a),
        .b(b),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing sat_sub_unsigned_8...");

        // Test 1: 10 - 5 = 5
        a = 8'd10; b = 8'd5; #10;
        if (result === 8'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=10, b=5, expected result=5, got result=%0d", result);
        end

        // Test 2: 5 - 10 = 0 (saturate)
        a = 8'd5; b = 8'd10; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=5, b=10, expected result=0, got result=%0d", result);
        end

        // Test 3: 255 - 0 = 255
        a = 8'd255; b = 8'd0; #10;
        if (result === 8'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=255, b=0, expected result=255, got result=%0d", result);
        end

        // Test 4: 0 - 255 = 0 (saturate)
        a = 8'd0; b = 8'd255; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=0, b=255, expected result=0, got result=%0d", result);
        end

        // Test 5: 100 - 100 = 0
        a = 8'd100; b = 8'd100; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=100, b=100, expected result=0, got result=%0d", result);
        end

        // Test 6: 200 - 50 = 150
        a = 8'd200; b = 8'd50; #10;
        if (result === 8'd150) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=200, b=50, expected result=150, got result=%0d", result);
        end

        // Test 7: 0 - 0 = 0
        a = 8'd0; b = 8'd0; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=0, b=0, expected result=0, got result=%0d", result);
        end

        // Test 8: 255 - 255 = 0
        a = 8'd255; b = 8'd255; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=255, b=255, expected result=0, got result=%0d", result);
        end

        // Test 9: 1 - 0 = 1
        a = 8'd1; b = 8'd0; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=1, b=0, expected result=1, got result=%0d", result);
        end

        // Test 10: 0 - 1 = 0 (saturate)
        a = 8'd0; b = 8'd1; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=0, b=1, expected result=0, got result=%0d", result);
        end

        // Test 11: 128 - 127 = 1
        a = 8'd128; b = 8'd127; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=128, b=127, expected result=1, got result=%0d", result);
        end

        // Test 12: 127 - 128 = 0 (saturate)
        a = 8'd127; b = 8'd128; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=127, b=128, expected result=0, got result=%0d", result);
        end

        // Test 13: 255 - 1 = 254
        a = 8'd255; b = 8'd1; #10;
        if (result === 8'd254) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=255, b=1, expected result=254, got result=%0d", result);
        end

        // Test 14: 1 - 255 = 0 (saturate)
        a = 8'd1; b = 8'd255; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=1, b=255, expected result=0, got result=%0d", result);
        end

        // Test 15: 50 - 49 = 1
        a = 8'd50; b = 8'd49; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=50, b=49, expected result=1, got result=%0d", result);
        end

        // Test 16: 49 - 50 = 0 (saturate)
        a = 8'd49; b = 8'd50; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=49, b=50, expected result=0, got result=%0d", result);
        end

        // Test 17: 200 - 200 = 0
        a = 8'd200; b = 8'd200; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=200, b=200, expected result=0, got result=%0d", result);
        end

        // Test 18: 170 - 85 = 85
        a = 8'd170; b = 8'd85; #10;
        if (result === 8'd85) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=170, b=85, expected result=85, got result=%0d", result);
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
