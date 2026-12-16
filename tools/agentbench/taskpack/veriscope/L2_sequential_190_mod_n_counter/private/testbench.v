`timescale 1ns/1ps

module tb_mod_n_counter;
    reg clk, rst, enable;
    wire [3:0] count;
    wire wrap;
    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    mod_n_counter uut(.clk(clk), .rst(rst), .enable(enable),
                      .count(count), .wrap(wrap));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [3:0] exp_count, input exp_wrap);
        begin
        @(posedge clk); #1;
        if (count === exp_count && wrap === exp_wrap) begin
            pass_count = pass_count + 1;
            $display("[PASS] count=%0d wrap=%b (expected count=%0d wrap=%b)", count, wrap, exp_count, exp_wrap);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] count=%0d wrap=%b (expected count=%0d wrap=%b)", count, wrap, exp_count, exp_wrap);
        end
        end
    endtask

    initial begin
        // Initialize and reset
        rst = 1; enable = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, count=0, wrap=0
        if (count === 4'd0 && wrap === 1'b0) begin
            pass_count = pass_count + 1; $display("[PASS] Reset: count=0 wrap=0");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] Reset: count=%0d wrap=%b", count, wrap);
        end

        // Release reset
        rst = 0;

        // Test 2: Enable off, hold at 0
        enable = 0;
        check(4'd0, 1'b0);

        // Test 3-13: Count through full cycle 0 to 11
        enable = 1;
        check(4'd1, 1'b0);   // Test 3
        check(4'd2, 1'b0);   // Test 4
        check(4'd3, 1'b0);   // Test 5
        check(4'd4, 1'b0);   // Test 6
        check(4'd5, 1'b0);   // Test 7
        check(4'd6, 1'b0);   // Test 8
        check(4'd7, 1'b0);   // Test 9
        check(4'd8, 1'b0);   // Test 10
        check(4'd9, 1'b0);   // Test 11
        check(4'd10, 1'b0);  // Test 12
        check(4'd11, 1'b1);  // Test 13: wrap pulse at count=11

        // Test 14: Wrap to 0
        check(4'd0, 1'b0);

        // Test 15-17: Continue into second cycle
        check(4'd1, 1'b0);
        check(4'd2, 1'b0);
        check(4'd3, 1'b0);

        // Test 18: Disable mid-count, hold at 3
        enable = 0;
        check(4'd3, 1'b0);

        // Test 19: Still holding
        check(4'd3, 1'b0);

        // Test 20-27: Re-enable, count from 3 to 11
        enable = 1;
        check(4'd4, 1'b0);
        check(4'd5, 1'b0);
        check(4'd6, 1'b0);
        check(4'd7, 1'b0);
        check(4'd8, 1'b0);
        check(4'd9, 1'b0);
        check(4'd10, 1'b0);
        check(4'd11, 1'b1);  // Test 27: wrap pulse again

        // Test 28: Wrap to 0 again
        check(4'd0, 1'b0);

        // Test 29: Reset mid-count
        enable = 1;
        check(4'd1, 1'b0);
        rst = 1;
        check(4'd0, 1'b0);   // Test 30: reset clears to 0

        // Test 31: Release reset, count again
        rst = 0; enable = 1;
        check(4'd1, 1'b0);

        // Test 32: wrap=0 when enable=0 at count=11
        // Count up to 11
        check(4'd2, 1'b0);
        check(4'd3, 1'b0);
        check(4'd4, 1'b0);
        check(4'd5, 1'b0);
        check(4'd6, 1'b0);
        check(4'd7, 1'b0);
        check(4'd8, 1'b0);
        check(4'd9, 1'b0);
        check(4'd10, 1'b0);

        // Now count=10, next clock will be 11
        // Disable enable before next clock
        enable = 0;
        check(4'd10, 1'b0);  // hold at 10

        enable = 1;
        check(4'd11, 1'b1);  // count=11, wrap=1

        // Disable at count=11 to verify wrap=0
        enable = 0;
        #1;
        if (wrap === 1'b0) begin
            pass_count = pass_count + 1; $display("[PASS] wrap=0 when enable=0 at count=11");
        end else begin
            fail_count = fail_count + 1; $display("[FAIL] wrap=%b expected 0 when enable=0 at count=11", wrap);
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
