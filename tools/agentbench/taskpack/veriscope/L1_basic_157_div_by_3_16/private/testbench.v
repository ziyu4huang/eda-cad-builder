`timescale 1ns/1ps

module tb_div_by_3_16;
    reg [15:0] dividend;
    wire [15:0] quotient;
    wire [1:0] remainder;

    // Instantiate the module under test
    div_by_3_16 uut (
        .dividend(dividend),
        .quotient(quotient),
        .remainder(remainder)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing div_by_3_16...");

        // Test 1: 0 / 3 = 0 remainder 0
        dividend = 16'd0; #10;
        if (quotient === 16'd0 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: dividend=0, expected q=0 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 2: 1 / 3 = 0 remainder 1
        dividend = 16'd1; #10;
        if (quotient === 16'd0 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: dividend=1, expected q=0 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 3: 2 / 3 = 0 remainder 2
        dividend = 16'd2; #10;
        if (quotient === 16'd0 && remainder === 2'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: dividend=2, expected q=0 r=2, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 4: 3 / 3 = 1 remainder 0
        dividend = 16'd3; #10;
        if (quotient === 16'd1 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: dividend=3, expected q=1 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 5: 4 / 3 = 1 remainder 1
        dividend = 16'd4; #10;
        if (quotient === 16'd1 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: dividend=4, expected q=1 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 6: 5 / 3 = 1 remainder 2
        dividend = 16'd5; #10;
        if (quotient === 16'd1 && remainder === 2'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: dividend=5, expected q=1 r=2, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 7: 6 / 3 = 2 remainder 0
        dividend = 16'd6; #10;
        if (quotient === 16'd2 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: dividend=6, expected q=2 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 8: 9 / 3 = 3 remainder 0
        dividend = 16'd9; #10;
        if (quotient === 16'd3 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: dividend=9, expected q=3 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 9: 10 / 3 = 3 remainder 1
        dividend = 16'd10; #10;
        if (quotient === 16'd3 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: dividend=10, expected q=3 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 10: 100 / 3 = 33 remainder 1
        dividend = 16'd100; #10;
        if (quotient === 16'd33 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: dividend=100, expected q=33 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 11: 255 / 3 = 85 remainder 0
        dividend = 16'd255; #10;
        if (quotient === 16'd85 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: dividend=255, expected q=85 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 12: 256 / 3 = 85 remainder 1
        dividend = 16'd256; #10;
        if (quotient === 16'd85 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: dividend=256, expected q=85 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 13: 1000 / 3 = 333 remainder 1
        dividend = 16'd1000; #10;
        if (quotient === 16'd333 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: dividend=1000, expected q=333 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 14: 1023 / 3 = 341 remainder 0
        dividend = 16'd1023; #10;
        if (quotient === 16'd341 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: dividend=1023, expected q=341 r=0, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 15: 4096 / 3 = 1365 remainder 1
        dividend = 16'd4096; #10;
        if (quotient === 16'd1365 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: dividend=4096, expected q=1365 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 16: 10000 / 3 = 3333 remainder 1
        dividend = 16'd10000; #10;
        if (quotient === 16'd3333 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: dividend=10000, expected q=3333 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 17: 32767 / 3 = 10922 remainder 1
        dividend = 16'd32767; #10;
        if (quotient === 16'd10922 && remainder === 2'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: dividend=32767, expected q=10922 r=1, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 18: 32768 / 3 = 10922 remainder 2
        dividend = 16'd32768; #10;
        if (quotient === 16'd10922 && remainder === 2'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: dividend=32768, expected q=10922 r=2, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 19: 65534 / 3 = 21844 remainder 2
        dividend = 16'd65534; #10;
        if (quotient === 16'd21844 && remainder === 2'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: dividend=65534, expected q=21844 r=2, got q=%0d r=%0d", quotient, remainder);
        end

        // Test 20: 65535 / 3 = 21845 remainder 0
        dividend = 16'd65535; #10;
        if (quotient === 16'd21845 && remainder === 2'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: dividend=65535, expected q=21845 r=0, got q=%0d r=%0d", quotient, remainder);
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
