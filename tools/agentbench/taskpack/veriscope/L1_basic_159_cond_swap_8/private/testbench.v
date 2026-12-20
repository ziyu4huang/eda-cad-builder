`timescale 1ns/1ps

module tb_cond_swap_8;
    reg [7:0] a;
    reg [7:0] b;
    reg swap;
    wire [7:0] out_a;
    wire [7:0] out_b;

    // Instantiate the module under test
    cond_swap_8 uut (
        .a(a),
        .b(b),
        .swap(swap),
        .out_a(out_a),
        .out_b(out_b)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing cond_swap_8...");

        // Test 1: No swap, different values
        a = 8'h12; b = 8'h34; swap = 1'b0; #10;
        if (out_a === 8'h12 && out_b === 8'h34) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=0x12, b=0x34, swap=0, expected out_a=0x12 out_b=0x34, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 2: Swap, different values
        a = 8'h12; b = 8'h34; swap = 1'b1; #10;
        if (out_a === 8'h34 && out_b === 8'h12) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=0x12, b=0x34, swap=1, expected out_a=0x34 out_b=0x12, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 3: No swap, equal values
        a = 8'hAA; b = 8'hAA; swap = 1'b0; #10;
        if (out_a === 8'hAA && out_b === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=0xAA, b=0xAA, swap=0, expected out_a=0xAA out_b=0xAA, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 4: Swap, equal values
        a = 8'hAA; b = 8'hAA; swap = 1'b1; #10;
        if (out_a === 8'hAA && out_b === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=0xAA, b=0xAA, swap=1, expected out_a=0xAA out_b=0xAA, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 5: No swap, boundary values FF and 00
        a = 8'hFF; b = 8'h00; swap = 1'b0; #10;
        if (out_a === 8'hFF && out_b === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=0xFF, b=0x00, swap=0, expected out_a=0xFF out_b=0x00, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 6: Swap, boundary values FF and 00
        a = 8'hFF; b = 8'h00; swap = 1'b1; #10;
        if (out_a === 8'h00 && out_b === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=0xFF, b=0x00, swap=1, expected out_a=0x00 out_b=0xFF, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 7: No swap, both zero
        a = 8'h00; b = 8'h00; swap = 1'b0; #10;
        if (out_a === 8'h00 && out_b === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=0x00, b=0x00, swap=0, expected out_a=0x00 out_b=0x00, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 8: Swap, both zero
        a = 8'h00; b = 8'h00; swap = 1'b1; #10;
        if (out_a === 8'h00 && out_b === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=0x00, b=0x00, swap=1, expected out_a=0x00 out_b=0x00, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 9: No swap, both max
        a = 8'hFF; b = 8'hFF; swap = 1'b0; #10;
        if (out_a === 8'hFF && out_b === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=0xFF, b=0xFF, swap=0, expected out_a=0xFF out_b=0xFF, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 10: Swap, both max
        a = 8'hFF; b = 8'hFF; swap = 1'b1; #10;
        if (out_a === 8'hFF && out_b === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=0xFF, b=0xFF, swap=1, expected out_a=0xFF out_b=0xFF, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 11: No swap, complementary values
        a = 8'hA5; b = 8'h5A; swap = 1'b0; #10;
        if (out_a === 8'hA5 && out_b === 8'h5A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=0xA5, b=0x5A, swap=0, expected out_a=0xA5 out_b=0x5A, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 12: Swap, complementary values
        a = 8'hA5; b = 8'h5A; swap = 1'b1; #10;
        if (out_a === 8'h5A && out_b === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=0xA5, b=0x5A, swap=1, expected out_a=0x5A out_b=0xA5, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 13: No swap, small values
        a = 8'h01; b = 8'h02; swap = 1'b0; #10;
        if (out_a === 8'h01 && out_b === 8'h02) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=0x01, b=0x02, swap=0, expected out_a=0x01 out_b=0x02, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 14: Swap, small values
        a = 8'h01; b = 8'h02; swap = 1'b1; #10;
        if (out_a === 8'h02 && out_b === 8'h01) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=0x01, b=0x02, swap=1, expected out_a=0x02 out_b=0x01, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 15: No swap, one zero one large
        a = 8'h00; b = 8'hFE; swap = 1'b0; #10;
        if (out_a === 8'h00 && out_b === 8'hFE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=0x00, b=0xFE, swap=0, expected out_a=0x00 out_b=0xFE, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
        end

        // Test 16: Swap, one zero one large
        a = 8'h00; b = 8'hFE; swap = 1'b1; #10;
        if (out_a === 8'hFE && out_b === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=0x00, b=0xFE, swap=1, expected out_a=0xFE out_b=0x00, got out_a=0x%02h out_b=0x%02h", out_a, out_b);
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
