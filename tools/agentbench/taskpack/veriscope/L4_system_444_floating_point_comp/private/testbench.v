`timescale 1ns/1ps

module tb_fp16_compare;

    reg [15:0] a, b;
    wire gt, eq, lt, unordered;

    fp16_compare uut (
        .a(a), .b(b),
        .gt(gt), .eq(eq), .lt(lt), .unordered(unordered)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input exp_gt, exp_eq, exp_lt, exp_unord;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            #1; // allow combinational propagation
            if (gt === exp_gt && eq === exp_eq && lt === exp_lt && unordered === exp_unord) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  a=0x%04h b=0x%04h gt=%b eq=%b lt=%b unord=%b (exp %b %b %b %b)",
                         a, b, gt, eq, lt, unordered, exp_gt, exp_eq, exp_lt, exp_unord);
            end
        end
    endtask

    // FP16 encoding helper constants:
    // +0     = 16'h0000
    // -0     = 16'h8000
    // +1.0   = 16'h3C00 (sign=0, exp=15, mant=0)
    // -1.0   = 16'hBC00
    // +2.0   = 16'h4000 (sign=0, exp=16, mant=0)
    // +0.5   = 16'h3800 (sign=0, exp=14, mant=0)
    // +Inf   = 16'h7C00
    // -Inf   = 16'hFC00
    // NaN    = 16'h7C01 (exp=31, mant!=0)
    // NaN2   = 16'h7E00
    // +denorm= 16'h0001 (smallest positive denorm)
    // -denorm= 16'h8001

    initial begin
        $display("Testing FP16 Comparator...");

        // Test 1: +0 == +0
        a = 16'h0000; b = 16'h0000;
        check(1'b0, 1'b1, 1'b0, 1'b0, "+0 == +0");

        // Test 2: +0 == -0
        a = 16'h0000; b = 16'h8000;
        check(1'b0, 1'b1, 1'b0, 1'b0, "+0 == -0");

        // Test 3: -0 == +0
        a = 16'h8000; b = 16'h0000;
        check(1'b0, 1'b1, 1'b0, 1'b0, "-0 == +0");

        // Test 4: -0 == -0
        a = 16'h8000; b = 16'h8000;
        check(1'b0, 1'b1, 1'b0, 1'b0, "-0 == -0");

        // Test 5: +1.0 > +0
        a = 16'h3C00; b = 16'h0000;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+1.0 > +0");

        // Test 6: +0 < +1.0
        a = 16'h0000; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "+0 < +1.0");

        // Test 7: +1.0 == +1.0
        a = 16'h3C00; b = 16'h3C00;
        check(1'b0, 1'b1, 1'b0, 1'b0, "+1.0 == +1.0");

        // Test 8: +2.0 > +1.0
        a = 16'h4000; b = 16'h3C00;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+2.0 > +1.0");

        // Test 9: +0.5 < +1.0
        a = 16'h3800; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "+0.5 < +1.0");

        // Test 10: -1.0 < +1.0
        a = 16'hBC00; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "-1.0 < +1.0");

        // Test 11: +1.0 > -1.0
        a = 16'h3C00; b = 16'hBC00;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+1.0 > -1.0");

        // Test 12: -1.0 == -1.0
        a = 16'hBC00; b = 16'hBC00;
        check(1'b0, 1'b1, 1'b0, 1'b0, "-1.0 == -1.0");

        // Test 13: -1.0 > -2.0 (less negative is greater)
        a = 16'hBC00; b = 16'hC000;
        check(1'b1, 1'b0, 1'b0, 1'b0, "-1.0 > -2.0");

        // Test 14: -2.0 < -1.0
        a = 16'hC000; b = 16'hBC00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "-2.0 < -1.0");

        // Test 15: +Inf > +1.0
        a = 16'h7C00; b = 16'h3C00;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+Inf > +1.0");

        // Test 16: +1.0 < +Inf
        a = 16'h3C00; b = 16'h7C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "+1.0 < +Inf");

        // Test 17: +Inf == +Inf
        a = 16'h7C00; b = 16'h7C00;
        check(1'b0, 1'b1, 1'b0, 1'b0, "+Inf == +Inf");

        // Test 18: -Inf == -Inf
        a = 16'hFC00; b = 16'hFC00;
        check(1'b0, 1'b1, 1'b0, 1'b0, "-Inf == -Inf");

        // Test 19: -Inf < +Inf
        a = 16'hFC00; b = 16'h7C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "-Inf < +Inf");

        // Test 20: +Inf > -Inf
        a = 16'h7C00; b = 16'hFC00;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+Inf > -Inf");

        // Test 21: -Inf < -1.0
        a = 16'hFC00; b = 16'hBC00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "-Inf < -1.0");

        // Test 22: NaN unordered with +1.0
        a = 16'h7C01; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b0, 1'b1, "NaN vs +1.0 unordered");

        // Test 23: +1.0 unordered with NaN
        a = 16'h3C00; b = 16'h7C01;
        check(1'b0, 1'b0, 1'b0, 1'b1, "+1.0 vs NaN unordered");

        // Test 24: NaN unordered with NaN
        a = 16'h7C01; b = 16'h7E00;
        check(1'b0, 1'b0, 1'b0, 1'b1, "NaN vs NaN unordered");

        // Test 25: NaN unordered with +Inf
        a = 16'h7C01; b = 16'h7C00;
        check(1'b0, 1'b0, 1'b0, 1'b1, "NaN vs +Inf unordered");

        // Test 26: NaN unordered with -Inf
        a = 16'h7E00; b = 16'hFC00;
        check(1'b0, 1'b0, 1'b0, 1'b1, "NaN vs -Inf unordered");

        // Test 27: NaN unordered with +0
        a = 16'h7C01; b = 16'h0000;
        check(1'b0, 1'b0, 1'b0, 1'b1, "NaN vs +0 unordered");

        // Test 28: Negative NaN unordered
        a = 16'hFC01; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b0, 1'b1, "-NaN vs +1.0 unordered");

        // Test 29: Denormalized > 0
        a = 16'h0001; b = 16'h0000;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+denorm > +0");

        // Test 30: -denorm < 0
        a = 16'h8001; b = 16'h0000;
        check(1'b0, 1'b0, 1'b1, 1'b0, "-denorm < +0");

        // Test 31: +denorm < +1.0
        a = 16'h0001; b = 16'h3C00;
        check(1'b0, 1'b0, 1'b1, 1'b0, "+denorm < +1.0");

        // Test 32: larger denorm > smaller denorm
        a = 16'h0002; b = 16'h0001;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+denorm(2) > +denorm(1)");

        // Test 33: +1.0 > -denorm
        a = 16'h3C00; b = 16'h8001;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+1.0 > -denorm");

        // Test 34: Positive number > negative number
        a = 16'h0001; b = 16'h8001;
        check(1'b1, 1'b0, 1'b0, 1'b0, "+denorm > -denorm");

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

    // Timeout
    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
