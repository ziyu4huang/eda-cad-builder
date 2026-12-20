`timescale 1ns/1ps

module tb_weighted_sum_8;
    reg [7:0] a;
    reg [7:0] b;
    reg [7:0] c;
    wire [15:0] result;

    weighted_sum_8 uut (
        .a(a),
        .b(b),
        .c(c),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] in_a;
        input [7:0] in_b;
        input [7:0] in_c;
        input [15:0] expected;
        begin
            test_num = test_num + 1;
            a = in_a; b = in_b; c = in_c; #10;
            if (result === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: 2*%0d + 3*%0d + %0d = %0d", test_num, in_a, in_b, in_c, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: 2*%0d + 3*%0d + %0d = %0d, expected %0d", test_num, in_a, in_b, in_c, result, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Weighted Sum...");

        // Test 1: All zeros
        check(8'd0, 8'd0, 8'd0, 16'd0);

        // Test 2: All ones
        check(8'd1, 8'd1, 8'd1, 16'd6);

        // Test 3: Maximum values
        check(8'd255, 8'd255, 8'd255, 16'd1530);

        // Test 4: Only a contributes
        check(8'd100, 8'd0, 8'd0, 16'd200);

        // Test 5: Only b contributes
        check(8'd0, 8'd100, 8'd0, 16'd300);

        // Test 6: Only c contributes
        check(8'd0, 8'd0, 8'd100, 16'd100);

        // Test 7: a=255, b=0, c=0
        check(8'd255, 8'd0, 8'd0, 16'd510);

        // Test 8: a=0, b=255, c=0
        check(8'd0, 8'd255, 8'd0, 16'd765);

        // Test 9: a=0, b=0, c=255
        check(8'd0, 8'd0, 8'd255, 16'd255);

        // Test 10: a=10, b=20, c=30
        check(8'd10, 8'd20, 8'd30, 16'd110);

        // Test 11: a=50, b=50, c=50
        check(8'd50, 8'd50, 8'd50, 16'd300);

        // Test 12: a=128, b=64, c=32
        check(8'd128, 8'd64, 8'd32, 16'd480);

        // Test 13: a=1, b=0, c=0
        check(8'd1, 8'd0, 8'd0, 16'd2);

        // Test 14: a=0, b=1, c=0
        check(8'd0, 8'd1, 8'd0, 16'd3);

        // Test 15: a=0, b=0, c=1
        check(8'd0, 8'd0, 8'd1, 16'd1);

        // Test 16: a=200, b=100, c=50
        check(8'd200, 8'd100, 8'd50, 16'd750);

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
endmodule
