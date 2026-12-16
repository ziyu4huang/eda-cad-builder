`timescale 1ns/1ps

module tb_bidir_counter_4bit;
    reg clk, rst, enable, dir;
    wire [3:0] count;
    integer pass_count = 0;
    integer fail_count = 0;

    bidir_counter_4bit uut(.clk(clk), .rst(rst), .enable(enable),
                           .dir(dir), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [3:0] expected);
        begin
        @(posedge clk); #1;
        if (count === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] dir=%b enable=%b -> count=%0d (expected %0d)", dir, enable, count, expected);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] dir=%b enable=%b -> count=%0d (expected %0d)", dir, enable, count, expected);
        end
        end
    endtask

    initial begin
        // Initialize and reset
        rst = 1; enable = 0; dir = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, count=0
        if (count === 4'd0) begin pass_count = pass_count + 1; $display("[PASS] Reset: count=0"); end
        else begin fail_count = fail_count + 1; $display("[FAIL] Reset: count=%0d expected 0", count); end

        // Release reset
        rst = 0;

        // Test 2: Enable off, hold at 0
        enable = 0; dir = 0;
        check(4'd0);

        // Test 3-7: Count up (dir=0) 1..5
        enable = 1; dir = 0;
        check(4'd1);
        check(4'd2);
        check(4'd3);
        check(4'd4);
        check(4'd5);

        // Test 8: Disable, hold at 5
        enable = 0;
        check(4'd5);

        // Test 9-12: Switch direction, count down from 5
        enable = 1; dir = 1;
        check(4'd4);
        check(4'd3);
        check(4'd2);
        check(4'd1);

        // Test 13: Count down to 0
        check(4'd0);

        // Test 14: Count down wrap: 0 -> 15
        check(4'd15);

        // Test 15: Continue down
        check(4'd14);

        // Test 16: Switch to up
        dir = 0;
        check(4'd15);

        // Test 17: Wrap up: 15 -> 0
        check(4'd0);

        // Test 18: Continue up
        check(4'd1);

        // Test 19-20: Count up more
        check(4'd2);
        check(4'd3);

        // Test 21: Reset mid-count
        rst = 1;
        check(4'd0);

        // Test 22: Release reset, count down from 0 -> wraps to 15
        rst = 0; enable = 1; dir = 1;
        check(4'd15);

        // Test 23: Continue down
        check(4'd14);

        // Test 24: Disable while counting down
        enable = 0;
        check(4'd14);

        // Test 25: Re-enable, switch to up
        enable = 1; dir = 0;
        check(4'd15);

        // Summary
        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
