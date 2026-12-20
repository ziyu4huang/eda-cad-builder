`timescale 1ns/1ps

module tb_nand3_gate;
    reg a, b, c;
    wire y;

    // Instantiate the module under test
    nand3_gate uut (
        .a(a),
        .b(b),
        .c(c),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing 3-input NAND gate...");

        // Test case 1: a=0, b=0, c=0 -> y=1
        a = 0; b = 0; c = 0; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 2: a=0, b=0, c=1 -> y=1
        a = 0; b = 0; c = 1; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 3: a=0, b=1, c=0 -> y=1
        a = 0; b = 1; c = 0; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 4: a=0, b=1, c=1 -> y=1
        a = 0; b = 1; c = 1; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 5: a=1, b=0, c=0 -> y=1
        a = 1; b = 0; c = 0; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 6: a=1, b=0, c=1 -> y=1
        a = 1; b = 0; c = 1; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 7: a=1, b=1, c=0 -> y=1
        a = 1; b = 1; c = 0; #10;
        if (y === 1'b1) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: ~(%b & %b & %b) = %b (expected 1)", a, b, c, y);
        end

        // Test case 8: a=1, b=1, c=1 -> y=0
        a = 1; b = 1; c = 1; #10;
        if (y === 1'b0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: ~(%b & %b & %b) = %b", a, b, c, y);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: ~(%b & %b & %b) = %b (expected 0)", a, b, c, y);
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
