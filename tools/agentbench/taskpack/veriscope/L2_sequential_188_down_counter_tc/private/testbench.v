`timescale 1ns/1ps

module tb_down_counter_tc;
    reg clk, rst, enable;
    wire [7:0] count;
    wire tc;
    integer pass_count = 0;
    integer fail_count = 0;

    down_counter_tc uut(.clk(clk), .rst(rst), .enable(enable),
                        .count(count), .tc(tc));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [7:0] exp_count, input exp_tc);
        begin
        @(posedge clk); #1;
        if (count === exp_count && tc === exp_tc) begin
            pass_count = pass_count + 1;
            $display("[PASS] count=%0d tc=%b (expected count=%0d tc=%b)", count, tc, exp_count, exp_tc);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] count=%0d tc=%b (expected count=%0d tc=%b)", count, tc, exp_count, exp_tc);
        end
        end
    endtask

    initial begin
        // Initialize and reset
        rst = 1; enable = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, count=255, tc=0 (enable=0)
        if (count === 8'd255 && tc === 1'b0) begin
            pass_count = pass_count + 1; $display("[PASS] Reset: count=255 tc=0");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] Reset: count=%0d tc=%b", count, tc);
        end

        // Release reset
        rst = 0;

        // Test 2: Enable off, hold at 255
        enable = 0;
        check(8'd255, 1'b0);

        // Test 3-7: Enable on, count down 254..250
        enable = 1;
        check(8'd254, 1'b0);
        check(8'd253, 1'b0);
        check(8'd252, 1'b0);
        check(8'd251, 1'b0);
        check(8'd250, 1'b0);

        // Test 8: Disable, hold at 250
        enable = 0;
        check(8'd250, 1'b0);

        // Test 9: Re-enable, count to 249
        enable = 1;
        check(8'd249, 1'b0);

        // Test 10: Reset mid-count
        rst = 1;
        check(8'd255, 1'b0);

        // Test 11: Release reset, count down from 255
        rst = 0; enable = 1;
        check(8'd254, 1'b0);

        // Now test terminal count behavior: reset and count all the way to 0
        // Load count near 0 by resetting and counting down a lot
        rst = 1;
        @(posedge clk); #1;
        rst = 0; enable = 1;

        // Count down from 255 to 3
        repeat(252) begin @(posedge clk); #1; end

        // Test 12: count should be 3
        if (count === 8'd3) begin
            pass_count = pass_count + 1; $display("[PASS] count=3 after counting down");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] count=%0d expected 3", count);
        end

        // Test 13: count=2
        check(8'd2, 1'b0);

        // Test 14: count=1
        check(8'd1, 1'b0);

        // Test 15: count=0, tc=1 (enable is 1)
        check(8'd0, 1'b1);

        // Test 16: Verify wrap from 0 to 255
        // The check(0,1) above clocked once with count=1->0. Now count=0, enable=1.
        // Next posedge: count = 0-1 = 255
        check(8'd255, 1'b0);

        // Test 17: Continue counting down
        check(8'd254, 1'b0);

        // Test 18: Disable at some point
        enable = 0;
        check(8'd254, 1'b0);

        // Test 19: Reset to 255 and test tc=0 when enable=0 and count=0
        rst = 1;
        @(posedge clk); #1;
        rst = 0; enable = 1;
        // Count down 255 cycles to reach 0
        repeat(255) begin @(posedge clk); #1; end

        // count should be 0 now
        if (count === 8'd0) begin
            pass_count = pass_count + 1; $display("[PASS] count=0 reached");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] count=%0d expected 0", count);
        end

        // Test 20: tc=0 when enable=0, count=0
        enable = 0;
        #1;
        if (tc === 1'b0) begin
            pass_count = pass_count + 1; $display("[PASS] tc=0 when enable=0 at count=0");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] tc=%b expected 0 when enable=0", tc);
        end

        // Test 21: tc=1 when enable=1, count=0
        enable = 1;
        #1;
        if (tc === 1'b1) begin
            pass_count = pass_count + 1; $display("[PASS] tc=1 when enable=1 at count=0");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] tc=%b expected 1 when enable=1 at count=0", tc);
        end

        // Summary
        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
