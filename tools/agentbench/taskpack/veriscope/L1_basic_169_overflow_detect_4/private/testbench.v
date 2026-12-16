`timescale 1ns/1ps

module tb_overflow_detect_4;
    reg [3:0] a;
    reg [3:0] b;
    reg sub;
    wire [3:0] result;
    wire overflow;

    // Instantiate the module under test
    overflow_detect_4 uut (
        .a(a),
        .b(b),
        .sub(sub),
        .result(result),
        .overflow(overflow)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing overflow_detect_4...");

        // ===== Addition tests (sub=0) =====

        // Test 1: 3+2=5, no overflow
        a = 4'b0011; b = 4'b0010; sub = 0; #10;
        if (result === 4'b0101 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=3, b=2, sub=0, expected result=5 overflow=0, got result=%0d overflow=%0d", result, overflow);
        end

        // Test 2: 5+4=9, overflow (positive+positive=negative)
        a = 4'b0101; b = 4'b0100; sub = 0; #10;
        if (result === 4'b1001 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=5, b=4, sub=0, expected result=1001 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 3: 7+1=8, overflow
        a = 4'b0111; b = 4'b0001; sub = 0; #10;
        if (result === 4'b1000 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=7, b=1, sub=0, expected result=1000 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 4: -3+(-4)=-7, no overflow
        a = 4'b1101; b = 4'b1100; sub = 0; #10;
        if (result === 4'b1001 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=-3, b=-4, sub=0, expected result=1001 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 5: -5+(-4)=-9, overflow (negative+negative=positive)
        a = 4'b1011; b = 4'b1100; sub = 0; #10;
        if (result === 4'b0111 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=-5, b=-4, sub=0, expected result=0111 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 6: -8+(-1)=-9, overflow
        a = 4'b1000; b = 4'b1111; sub = 0; #10;
        if (result === 4'b0111 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=-8, b=-1, sub=0, expected result=0111 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 7: 0+0=0, no overflow
        a = 4'b0000; b = 4'b0000; sub = 0; #10;
        if (result === 4'b0000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=0, b=0, sub=0, expected result=0 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 8: 3+(-3)=0, no overflow
        a = 4'b0011; b = 4'b1101; sub = 0; #10;
        if (result === 4'b0000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=3, b=-3, sub=0, expected result=0 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 9: 7+0=7, no overflow
        a = 4'b0111; b = 4'b0000; sub = 0; #10;
        if (result === 4'b0111 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=7, b=0, sub=0, expected result=0111 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 10: -8+0=-8, no overflow
        a = 4'b1000; b = 4'b0000; sub = 0; #10;
        if (result === 4'b1000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=-8, b=0, sub=0, expected result=1000 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 11: 7+7=14, overflow
        a = 4'b0111; b = 4'b0111; sub = 0; #10;
        if (result === 4'b1110 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=7, b=7, sub=0, expected result=1110 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 12: -8+(-8)=-16, overflow
        a = 4'b1000; b = 4'b1000; sub = 0; #10;
        if (result === 4'b0000 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=-8, b=-8, sub=0, expected result=0000 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // ===== Subtraction tests (sub=1) =====

        // Test 13: 3-2=1, no overflow
        a = 4'b0011; b = 4'b0010; sub = 1; #10;
        if (result === 4'b0001 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=3, b=2, sub=1, expected result=0001 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 14: 3-5=-2, no overflow
        a = 4'b0011; b = 4'b0101; sub = 1; #10;
        if (result === 4'b1110 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=3, b=5, sub=1, expected result=1110 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 15: 7-(-1)=8, overflow (positive-negative=negative)
        a = 4'b0111; b = 4'b1111; sub = 1; #10;
        if (result === 4'b1000 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=7, b=-1, sub=1, expected result=1000 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 16: -8-1=-9, overflow (negative-positive=positive)
        a = 4'b1000; b = 4'b0001; sub = 1; #10;
        if (result === 4'b0111 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=-8, b=1, sub=1, expected result=0111 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 17: 0-0=0, no overflow
        a = 4'b0000; b = 4'b0000; sub = 1; #10;
        if (result === 4'b0000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=0, b=0, sub=1, expected result=0000 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 18: -1-(-1)=0, no overflow
        a = 4'b1111; b = 4'b1111; sub = 1; #10;
        if (result === 4'b0000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=-1, b=-1, sub=1, expected result=0000 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 19: 6-(-2)=8, overflow
        a = 4'b0110; b = 4'b1110; sub = 1; #10;
        if (result === 4'b1000 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: a=6, b=-2, sub=1, expected result=1000 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 20: -7-2=-9, overflow
        a = 4'b1001; b = 4'b0010; sub = 1; #10;
        if (result === 4'b0111 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: a=-7, b=2, sub=1, expected result=0111 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 21: -3-(-5)=2, no overflow
        a = 4'b1101; b = 4'b1011; sub = 1; #10;
        if (result === 4'b0010 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: a=-3, b=-5, sub=1, expected result=0010 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 22: 5-3=2, no overflow
        a = 4'b0101; b = 4'b0011; sub = 1; #10;
        if (result === 4'b0010 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: a=5, b=3, sub=1, expected result=0010 overflow=0, got result=%b overflow=%0d", result, overflow);
        end

        // Test 23: 7-(-8)=15, overflow
        a = 4'b0111; b = 4'b1000; sub = 1; #10;
        if (result === 4'b1111 && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23: a=7, b=-8, sub=1, expected result=1111 overflow=1, got result=%b overflow=%0d", result, overflow);
        end

        // Test 24: -8-(-8)=0, no overflow
        a = 4'b1000; b = 4'b1000; sub = 1; #10;
        if (result === 4'b0000 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24: a=-8, b=-8, sub=1, expected result=0000 overflow=0, got result=%b overflow=%0d", result, overflow);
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
