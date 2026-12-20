`timescale 1ns/1ps

module tb_fp16_mult;

    reg [15:0] a;
    reg [15:0] b;
    wire [15:0] product;

    fp16_mult uut (
        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [15:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            #10;
            if (product === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  a=%h, b=%h, product=%h (exp %h)", a, b, product, expected);
            end
        end
    endtask

    // FP16 encoding helper constants:
    // 1.0  = 0_01111_0000000000 = 16'h3C00
    // 2.0  = 0_10000_0000000000 = 16'h4000
    // 0.5  = 0_01110_0000000000 = 16'h3800
    // 3.0  = 0_10000_1000000000 = 16'h4200
    // 4.0  = 0_10001_0000000000 = 16'h4400
    // 1.5  = 0_01111_1000000000 = 16'h3E00
    // -1.0 = 1_01111_0000000000 = 16'hBC00
    // -2.0 = 1_10000_0000000000 = 16'hC000
    // 0.0  = 0_00000_0000000000 = 16'h0000
    // -0.0 = 1_00000_0000000000 = 16'h8000
    // inf  = 0_11111_0000000000 = 16'h7C00
    // -inf = 1_11111_0000000000 = 16'hFC00
    // NaN  = 0_11111_1000000000 = 16'h7E00

    initial begin
        $display("Testing FP16 Multiplier...");

        // Test 1: 1.0 * 1.0 = 1.0
        a = 16'h3C00; b = 16'h3C00;
        check(16'h3C00, "1.0 * 1.0 = 1.0");

        // Test 2: 2.0 * 3.0 = 6.0
        // 6.0 = 0_10001_1000000000 = 16'h4600
        a = 16'h4000; b = 16'h4200;
        check(16'h4600, "2.0 * 3.0 = 6.0");

        // Test 3: 1.0 * 2.0 = 2.0
        a = 16'h3C00; b = 16'h4000;
        check(16'h4000, "1.0 * 2.0 = 2.0");

        // Test 4: 2.0 * 0.5 = 1.0
        a = 16'h4000; b = 16'h3800;
        check(16'h3C00, "2.0 * 0.5 = 1.0");

        // Test 5: 1.0 * -1.0 = -1.0
        a = 16'h3C00; b = 16'hBC00;
        check(16'hBC00, "1.0 * -1.0 = -1.0");

        // Test 6: -2.0 * -3.0 = 6.0
        a = 16'hC000; b = 16'hC200;
        check(16'h4600, "-2.0 * -3.0 = 6.0");

        // Test 7: 0.0 * 1.0 = 0.0
        a = 16'h0000; b = 16'h3C00;
        check(16'h0000, "0.0 * 1.0 = 0.0");

        // Test 8: -0.0 * 1.0 = -0.0
        a = 16'h8000; b = 16'h3C00;
        check(16'h8000, "-0.0 * 1.0 = -0.0");

        // Test 9: 0.0 * 0.0 = 0.0
        a = 16'h0000; b = 16'h0000;
        check(16'h0000, "0.0 * 0.0 = 0.0");

        // Test 10: inf * 2.0 = inf
        a = 16'h7C00; b = 16'h4000;
        check(16'h7C00, "inf * 2.0 = inf");

        // Test 11: -inf * 2.0 = -inf
        a = 16'hFC00; b = 16'h4000;
        check(16'hFC00, "-inf * 2.0 = -inf");

        // Test 12: inf * -1.0 = -inf
        a = 16'h7C00; b = 16'hBC00;
        check(16'hFC00, "inf * -1.0 = -inf");

        // Test 13: inf * 0.0 = NaN
        a = 16'h7C00; b = 16'h0000;
        check(16'h7E00, "inf * 0.0 = NaN");

        // Test 14: NaN * 1.0 = NaN
        a = 16'h7E00; b = 16'h3C00;
        check(16'h7E00, "NaN * 1.0 = NaN");

        // Test 15: NaN * 0.0 = NaN
        a = 16'h7E00; b = 16'h0000;
        check(16'h7E00, "NaN * 0.0 = NaN");

        // Test 16: 1.5 * 1.5 = 2.25
        // 2.25 = 0_10000_0010000000 = 16'h4080
        a = 16'h3E00; b = 16'h3E00;
        check(16'h4080, "1.5 * 1.5 = 2.25");

        // Test 17: 4.0 * 0.5 = 2.0
        a = 16'h4400; b = 16'h3800;
        check(16'h4000, "4.0 * 0.5 = 2.0");

        // Test 18: Large number overflow -> inf
        // 65504 (max normal) = 0_11110_1111111111 = 16'h7BFF
        // 2.0 * 65504 would overflow
        a = 16'h4000; b = 16'h7BFF;
        check(16'h7C00, "2.0 * max_normal = inf (overflow)");

        // Test 19: Small number underflow -> 0
        // Smallest normal: 0_00001_0000000000 = 16'h0400 (2^-14)
        // 0.5 * smallest = 2^-15 which is underflow for normal
        a = 16'h3800; b = 16'h0400;
        check(16'h0000, "0.5 * min_normal = 0 (underflow)");

        // Test 20: 2.0 * 2.0 = 4.0
        a = 16'h4000; b = 16'h4000;
        check(16'h4400, "2.0 * 2.0 = 4.0");

        // Test 21: -1.0 * -1.0 = 1.0
        a = 16'hBC00; b = 16'hBC00;
        check(16'h3C00, "-1.0 * -1.0 = 1.0");

        // Test 22: 0.5 * 0.5 = 0.25
        // 0.25 = 0_01101_0000000000 = 16'h3400
        a = 16'h3800; b = 16'h3800;
        check(16'h3400, "0.5 * 0.5 = 0.25");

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
