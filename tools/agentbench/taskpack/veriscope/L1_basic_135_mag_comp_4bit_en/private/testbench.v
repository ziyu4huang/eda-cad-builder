`timescale 1ns/1ps

module tb_mag_comp_4bit_en;
    reg [3:0] a, b;
    reg enable;
    wire gt, eq, lt;

    mag_comp_4bit_en uut (
        .a(a),
        .b(b),
        .enable(enable),
        .gt(gt),
        .eq(eq),
        .lt(lt)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_gt, exp_eq, exp_lt;
        begin
            if (gt === exp_gt && eq === exp_eq && lt === exp_lt) begin
                pass_count = pass_count + 1;
                $display("[PASS] a=%d b=%d en=%b -> gt=%b eq=%b lt=%b",
                         a, b, enable, gt, eq, lt);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] a=%d b=%d en=%b -> gt=%b eq=%b lt=%b (expected gt=%b eq=%b lt=%b)",
                         a, b, enable, gt, eq, lt, exp_gt, exp_eq, exp_lt);
            end
        end
    endtask

    initial begin
        $display("Testing 4-bit Magnitude Comparator with Enable...");

        // Tests 1-4: enable=0, outputs should always be 0
        // Test 1: enable=0, a > b
        a = 4'd10; b = 4'd5; enable = 0; #10;
        check(0, 0, 0);

        // Test 2: enable=0, a == b
        a = 4'd7; b = 4'd7; enable = 0; #10;
        check(0, 0, 0);

        // Test 3: enable=0, a < b
        a = 4'd3; b = 4'd12; enable = 0; #10;
        check(0, 0, 0);

        // Test 4: enable=0, both zero
        a = 4'd0; b = 4'd0; enable = 0; #10;
        check(0, 0, 0);

        // Tests 5-10: equal values with enable=1
        // Test 5: both zero
        a = 4'd0; b = 4'd0; enable = 1; #10;
        check(0, 1, 0);

        // Test 6: both max
        a = 4'd15; b = 4'd15; enable = 1; #10;
        check(0, 1, 0);

        // Test 7: equal mid value
        a = 4'd8; b = 4'd8; enable = 1; #10;
        check(0, 1, 0);

        // Tests 8-14: a > b with enable=1
        // Test 8
        a = 4'd1; b = 4'd0; enable = 1; #10;
        check(1, 0, 0);

        // Test 9
        a = 4'd15; b = 4'd0; enable = 1; #10;
        check(1, 0, 0);

        // Test 10
        a = 4'd15; b = 4'd14; enable = 1; #10;
        check(1, 0, 0);

        // Test 11
        a = 4'd10; b = 4'd5; enable = 1; #10;
        check(1, 0, 0);

        // Test 12
        a = 4'd8; b = 4'd7; enable = 1; #10;
        check(1, 0, 0);

        // Tests 13-18: a < b with enable=1
        // Test 13
        a = 4'd0; b = 4'd1; enable = 1; #10;
        check(0, 0, 1);

        // Test 14
        a = 4'd0; b = 4'd15; enable = 1; #10;
        check(0, 0, 1);

        // Test 15
        a = 4'd14; b = 4'd15; enable = 1; #10;
        check(0, 0, 1);

        // Test 16
        a = 4'd5; b = 4'd10; enable = 1; #10;
        check(0, 0, 1);

        // Test 17
        a = 4'd7; b = 4'd8; enable = 1; #10;
        check(0, 0, 1);

        // Test 18: consecutive values, a < b
        a = 4'd3; b = 4'd4; enable = 1; #10;
        check(0, 0, 1);

        // Test 19: consecutive values, a > b
        a = 4'd4; b = 4'd3; enable = 1; #10;
        check(1, 0, 0);

        // Test 20: equal at 1
        a = 4'd1; b = 4'd1; enable = 1; #10;
        check(0, 1, 0);

        // Test 21: enable=0 with max values
        a = 4'd15; b = 4'd15; enable = 0; #10;
        check(0, 0, 0);

        // Test 22: large difference, a > b
        a = 4'd12; b = 4'd2; enable = 1; #10;
        check(1, 0, 0);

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
