`timescale 1ns/1ps

module tb_duty_cycle_meas;

    reg clk, rst, signal_in;
    wire [7:0] high_count, low_count;
    wire period_done;

    duty_cycle_meas uut(
        .clk(clk), .rst(rst), .signal_in(signal_in),
        .high_count(high_count), .low_count(low_count), .period_done(period_done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    initial begin
        // Reset
        rst = 1; signal_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset, outputs should be 0
        if (high_count === 8'd0 && low_count === 8'd0 && period_done === 1'b0) begin
            $display("[PASS] All outputs zero after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: high=%0d, low=%0d, done=%b", high_count, low_count, period_done);
            fail_count = fail_count + 1;
        end

        // Generate first period of signal_in: 6 high, 4 low (period=10)
        // First rising edge starts measurement
        // signal_in goes high for 6 cycles, then low for 4 cycles, then high again

        // First rising edge (start of measurement)
        signal_in = 1;
        @(posedge clk); #1; // cycle 1: rising edge detected, h_cnt=1

        // Remain high for 5 more cycles (total high = 6)
        for (i = 0; i < 5; i = i + 1) begin
            @(posedge clk); #1;
        end
        // h_cnt should be 6

        // Go low for 4 cycles
        signal_in = 0;
        for (i = 0; i < 4; i = i + 1) begin
            @(posedge clk); #1;
        end
        // l_cnt should be 4

        // Second rising edge: ends first period, starts second
        signal_in = 1;
        @(posedge clk); #1;

        // Check period_done and counts
        if (period_done === 1'b1) begin
            $display("[PASS] period_done=1 after first full period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] period_done=%b, expected 1", period_done);
            fail_count = fail_count + 1;
        end

        if (high_count === 8'd6) begin
            $display("[PASS] high_count=6 for first period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] high_count=%0d, expected 6", high_count);
            fail_count = fail_count + 1;
        end

        if (low_count === 8'd4) begin
            $display("[PASS] low_count=4 for first period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] low_count=%0d, expected 4", low_count);
            fail_count = fail_count + 1;
        end

        // Verify period_done is only 1 cycle wide
        @(posedge clk); #1;
        if (period_done === 1'b0) begin
            $display("[PASS] period_done returns to 0 after 1 cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] period_done=%b, expected 0 (should be 1-cycle pulse)", period_done);
            fail_count = fail_count + 1;
        end

        // Continue with second period: 3 high, 7 low (period=10)
        // Already 2 cycles high (from rising edge + one more)
        // Need 1 more high cycle (total 3)
        @(posedge clk); #1; // 3 high cycles total

        // Go low for 7 cycles
        signal_in = 0;
        for (i = 0; i < 7; i = i + 1) begin
            @(posedge clk); #1;
        end

        // Third rising edge: ends second period
        signal_in = 1;
        @(posedge clk); #1;

        if (period_done === 1'b1) begin
            $display("[PASS] period_done=1 after second full period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] period_done=%b, expected 1", period_done);
            fail_count = fail_count + 1;
        end

        if (high_count === 8'd3) begin
            $display("[PASS] high_count=3 for second period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] high_count=%0d, expected 3", high_count);
            fail_count = fail_count + 1;
        end

        if (low_count === 8'd7) begin
            $display("[PASS] low_count=7 for second period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] low_count=%0d, expected 7", low_count);
            fail_count = fail_count + 1;
        end

        // Test reset mid-measurement
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        if (high_count === 8'd0 && low_count === 8'd0 && period_done === 1'b0) begin
            $display("[PASS] All outputs zero after mid-measurement reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset: high=%0d, low=%0d, done=%b", high_count, low_count, period_done);
            fail_count = fail_count + 1;
        end

        // Third period after reset: 2 high, 2 low (period=4)
        signal_in = 0;
        @(posedge clk); #1;

        // First rising edge (start measurement)
        signal_in = 1;
        @(posedge clk); #1; // h=1

        @(posedge clk); #1; // h=2

        signal_in = 0;
        @(posedge clk); #1; // l=1
        @(posedge clk); #1; // l=2

        // Next rising edge
        signal_in = 1;
        @(posedge clk); #1;

        if (period_done === 1'b1) begin
            $display("[PASS] period_done=1 after post-reset period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] period_done=%b, expected 1", period_done);
            fail_count = fail_count + 1;
        end

        if (high_count === 8'd2) begin
            $display("[PASS] high_count=2 for post-reset period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] high_count=%0d, expected 2", high_count);
            fail_count = fail_count + 1;
        end

        if (low_count === 8'd2) begin
            $display("[PASS] low_count=2 for post-reset period");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] low_count=%0d, expected 2", low_count);
            fail_count = fail_count + 1;
        end

        #20;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
