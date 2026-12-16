`timescale 1ns/1ps

module tb_xnor3_gate;
    reg a, b, c;
    wire y;

    // Instantiate the module under test
    xnor3_gate uut (
        .a(a),
        .b(b),
        .c(c),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    reg expected;

    initial begin
        $display("Testing 3-input XNOR gate...");

        // Test case 1: a=0, b=0, c=0 -> y=1 (0 ones = even)
        a = 0; b = 0; c = 0; #10;
        expected = 1'b1;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 2: a=0, b=0, c=1 -> y=0 (1 one = odd)
        a = 0; b = 0; c = 1; #10;
        expected = 1'b0;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 3: a=0, b=1, c=0 -> y=0 (1 one = odd)
        a = 0; b = 1; c = 0; #10;
        expected = 1'b0;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 4: a=0, b=1, c=1 -> y=1 (2 ones = even)
        a = 0; b = 1; c = 1; #10;
        expected = 1'b1;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 5: a=1, b=0, c=0 -> y=0 (1 one = odd)
        a = 1; b = 0; c = 0; #10;
        expected = 1'b0;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 6: a=1, b=0, c=1 -> y=1 (2 ones = even)
        a = 1; b = 0; c = 1; #10;
        expected = 1'b1;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 7: a=1, b=1, c=0 -> y=1 (2 ones = even)
        a = 1; b = 1; c = 0; #10;
        expected = 1'b1;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
        end

        // Test case 8: a=1, b=1, c=1 -> y=0 (3 ones = odd)
        a = 1; b = 1; c = 1; #10;
        expected = 1'b0;
        if (y === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: XNOR(%b, %b, %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: XNOR(%b, %b, %b) = %b (expected %b)", a, b, c, y, expected);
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
