`timescale 1ns/1ps

module tb_gcd_8bit;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] result;

    // Instantiate the module under test
    gcd_8bit uut (
        .a(a),
        .b(b),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing gcd_8bit...");

        // Test 1: gcd(0,0) = 0
        a = 8'd0; b = 8'd0; #10;
        if (result === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=0, b=0, expected result=0, got result=%0d", result);
        end

        // Test 2: gcd(0,5) = 5
        a = 8'd0; b = 8'd5; #10;
        if (result === 8'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=0, b=5, expected result=5, got result=%0d", result);
        end

        // Test 3: gcd(5,0) = 5
        a = 8'd5; b = 8'd0; #10;
        if (result === 8'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=5, b=0, expected result=5, got result=%0d", result);
        end

        // Test 4: gcd(12,8) = 4
        a = 8'd12; b = 8'd8; #10;
        if (result === 8'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=12, b=8, expected result=4, got result=%0d", result);
        end

        // Test 5: gcd(255,255) = 255
        a = 8'd255; b = 8'd255; #10;
        if (result === 8'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=255, b=255, expected result=255, got result=%0d", result);
        end

        // Test 6: gcd(6,4) = 2
        a = 8'd6; b = 8'd4; #10;
        if (result === 8'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=6, b=4, expected result=2, got result=%0d", result);
        end

        // Test 7: gcd(15,10) = 5
        a = 8'd15; b = 8'd10; #10;
        if (result === 8'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=15, b=10, expected result=5, got result=%0d", result);
        end

        // Test 8: gcd(100,75) = 25
        a = 8'd100; b = 8'd75; #10;
        if (result === 8'd25) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=100, b=75, expected result=25, got result=%0d", result);
        end

        // Test 9: gcd(7,13) = 1 (coprime)
        a = 8'd7; b = 8'd13; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=7, b=13, expected result=1, got result=%0d", result);
        end

        // Test 10: gcd(48,36) = 12
        a = 8'd48; b = 8'd36; #10;
        if (result === 8'd12) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=48, b=36, expected result=12, got result=%0d", result);
        end

        // Test 11: gcd(1,1) = 1
        a = 8'd1; b = 8'd1; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=1, b=1, expected result=1, got result=%0d", result);
        end

        // Test 12: gcd(1,255) = 1
        a = 8'd1; b = 8'd255; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=1, b=255, expected result=1, got result=%0d", result);
        end

        // Test 13: gcd(200,150) = 50
        a = 8'd200; b = 8'd150; #10;
        if (result === 8'd50) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=200, b=150, expected result=50, got result=%0d", result);
        end

        // Test 14: gcd(36,48) = 12 (swapped from Test 10)
        a = 8'd36; b = 8'd48; #10;
        if (result === 8'd12) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=36, b=48, expected result=12, got result=%0d", result);
        end

        // Test 15: gcd(17,19) = 1 (both prime)
        a = 8'd17; b = 8'd19; #10;
        if (result === 8'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=17, b=19, expected result=1, got result=%0d", result);
        end

        // Test 16: gcd(128,64) = 64
        a = 8'd128; b = 8'd64; #10;
        if (result === 8'd64) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=128, b=64, expected result=64, got result=%0d", result);
        end

        // Test 17: gcd(84,42) = 42
        a = 8'd84; b = 8'd42; #10;
        if (result === 8'd42) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=84, b=42, expected result=42, got result=%0d", result);
        end

        // Test 18: gcd(252,180) = 36
        a = 8'd252; b = 8'd180; #10;
        if (result === 8'd36) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=252, b=180, expected result=36, got result=%0d", result);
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
