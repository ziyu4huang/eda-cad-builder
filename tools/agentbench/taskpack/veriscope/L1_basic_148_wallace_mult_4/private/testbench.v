`timescale 1ns/1ps

module tb_wallace_mult_4;
    reg [3:0] a, b;
    wire [7:0] product;

    wallace_mult_4 uut (
        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    reg [7:0] expected;

    task check;
        input [3:0] ta, tb;
        input integer test_num;
        begin
            a = ta; b = tb;
            #10;
            expected = ta * tb;
            if (product === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: a=%0d b=%0d -> product=%0d (expected %0d)",
                         test_num, ta, tb, product, expected);
            end
        end
    endtask

    initial begin
        $display("Testing wallace_mult_4...");

        // Test 1: 0 * 0 = 0
        check(4'd0, 4'd0, 1);

        // Test 2: 1 * 1 = 1
        check(4'd1, 4'd1, 2);

        // Test 3: 15 * 15 = 225 (max product)
        check(4'd15, 4'd15, 3);

        // Test 4: 0 * 15 = 0 (zero multiplicand)
        check(4'd0, 4'd15, 4);

        // Test 5: 15 * 0 = 0 (zero multiplier)
        check(4'd15, 4'd0, 5);

        // Test 6: 3 * 5 = 15
        check(4'd3, 4'd5, 6);

        // Test 7: 7 * 9 = 63
        check(4'd7, 4'd9, 7);

        // Test 8: 8 * 8 = 64
        check(4'd8, 4'd8, 8);

        // Test 9: 1 * 2 = 2 (power of 2 multiplier)
        check(4'd1, 4'd2, 9);

        // Test 10: 2 * 1 = 2 (power of 2 multiplicand)
        check(4'd2, 4'd1, 10);

        // Test 11: 4 * 3 = 12 (power of 2 * odd)
        check(4'd4, 4'd3, 11);

        // Test 12: 3 * 4 = 12 (commutative check)
        check(4'd3, 4'd4, 12);

        // Test 13: 8 * 1 = 8 (power of 2)
        check(4'd8, 4'd1, 13);

        // Test 14: 1 * 8 = 8 (commutative)
        check(4'd1, 4'd8, 14);

        // Test 15: 2 * 8 = 16 (two powers of 2)
        check(4'd2, 4'd8, 15);

        // Test 16: 4 * 4 = 16
        check(4'd4, 4'd4, 16);

        // Test 17: 15 * 1 = 15 (identity)
        check(4'd15, 4'd1, 17);

        // Test 18: 1 * 15 = 15 (identity commutative)
        check(4'd1, 4'd15, 18);

        // Test 19: 6 * 7 = 42
        check(4'd6, 4'd7, 19);

        // Test 20: 10 * 10 = 100
        check(4'd10, 4'd10, 20);

        // Test 21: 13 * 11 = 143
        check(4'd13, 4'd11, 21);

        // Test 22: 9 * 14 = 126
        check(4'd9, 4'd14, 22);

        // Test 23: 12 * 5 = 60
        check(4'd12, 4'd5, 23);

        // Test 24: 2 * 2 = 4
        check(4'd2, 4'd2, 24);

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
