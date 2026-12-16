`timescale 1ns/1ps

module tb_wallace_tree_8x8;

    reg  [7:0] a;
    reg  [7:0] b;
    wire [15:0] product;

    wallace_tree_8x8 uut (
        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i, j;
    reg [15:0] expected;

    task check_result;
        input [15:0] exp;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (product === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - product=%0d (exp %0d), a=%0d, b=%0d",
                         test_num, test_desc, product, exp, a, b);
            end
        end
    endtask

    initial begin
        $display("Testing 8x8 Wallace Tree Multiplier...");

        // Test 1: 0 * 0 = 0
        a = 8'd0; b = 8'd0;
        #10;
        check_result(16'd0, "0 * 0 = 0");

        // Test 2: 1 * 1 = 1
        a = 8'd1; b = 8'd1;
        #10;
        check_result(16'd1, "1 * 1 = 1");

        // Test 3: 255 * 255 = 65025
        a = 8'd255; b = 8'd255;
        #10;
        check_result(16'd65025, "255 * 255 = 65025");

        // Test 4: 255 * 0 = 0
        a = 8'd255; b = 8'd0;
        #10;
        check_result(16'd0, "255 * 0 = 0");

        // Test 5: 0 * 255 = 0
        a = 8'd0; b = 8'd255;
        #10;
        check_result(16'd0, "0 * 255 = 0");

        // Test 6: 128 * 2 = 256
        a = 8'd128; b = 8'd2;
        #10;
        check_result(16'd256, "128 * 2 = 256");

        // Test 7: 15 * 17 = 255
        a = 8'd15; b = 8'd17;
        #10;
        check_result(16'd255, "15 * 17 = 255");

        // Test 8: 200 * 200 = 40000
        a = 8'd200; b = 8'd200;
        #10;
        check_result(16'd40000, "200 * 200 = 40000");

        // Test 9: 1 * 255 = 255
        a = 8'd1; b = 8'd255;
        #10;
        check_result(16'd255, "1 * 255 = 255");

        // Test 10: 255 * 1 = 255
        a = 8'd255; b = 8'd1;
        #10;
        check_result(16'd255, "255 * 1 = 255");

        // Test 11: 100 * 100 = 10000
        a = 8'd100; b = 8'd100;
        #10;
        check_result(16'd10000, "100 * 100 = 10000");

        // Test 12: 85 * 3 = 255
        a = 8'd85; b = 8'd3;
        #10;
        check_result(16'd255, "85 * 3 = 255");

        // Test 13: 16 * 16 = 256
        a = 8'd16; b = 8'd16;
        #10;
        check_result(16'd256, "16 * 16 = 256");

        // Test 14: 128 * 128 = 16384
        a = 8'd128; b = 8'd128;
        #10;
        check_result(16'd16384, "128 * 128 = 16384");

        // Test 15: 7 * 37 = 259
        a = 8'd7; b = 8'd37;
        #10;
        check_result(16'd259, "7 * 37 = 259");

        // Tests 16-35: Exhaustive random-ish patterns
        a = 8'd170; b = 8'd85;
        #10;
        check_result(16'd14450, "170 * 85 = 14450");

        a = 8'd12; b = 8'd34;
        #10;
        check_result(16'd408, "12 * 34 = 408");

        a = 8'd99; b = 8'd101;
        #10;
        check_result(16'd9999, "99 * 101 = 9999");

        a = 8'd250; b = 8'd250;
        #10;
        check_result(16'd62500, "250 * 250 = 62500");

        a = 8'd64; b = 8'd64;
        #10;
        check_result(16'd4096, "64 * 64 = 4096");

        // Tests 21-30: Sweep some values
        for (i = 0; i < 10; i = i + 1) begin
            a = i * 25;
            b = 255 - i * 20;
            #10;
            expected = a * b;
            test_num = test_num + 1;
            if (product === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: sweep %0d*%0d - product=%0d (exp %0d)",
                         test_num, a, b, product, expected);
            end
        end

        // Tests 31-40: Powers of 2
        for (i = 0; i < 8; i = i + 1) begin
            a = 1 << i;
            b = 1 << (7 - i);
            #10;
            expected = a * b;
            test_num = test_num + 1;
            if (product === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: pow2 %0d*%0d - product=%0d (exp %0d)",
                         test_num, a, b, product, expected);
            end
        end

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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
