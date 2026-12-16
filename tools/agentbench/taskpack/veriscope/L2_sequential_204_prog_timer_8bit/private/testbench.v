`timescale 1ns/1ps

module tb_prog_timer_8bit;

    reg clk, rst, start;
    reg [7:0] period;
    wire expired, running;

    prog_timer_8bit uut(
        .clk(clk), .rst(rst), .start(start), .period(period),
        .expired(expired), .running(running)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    initial begin
        // Reset
        rst = 1; start = 0; period = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset, running=0, expired=0
        if (running === 1'b0 && expired === 1'b0) begin
            $display("[PASS] running=0, expired=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Start timer with period=5
        period = 8'd5;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Check running is now 1
        if (running === 1'b1) begin
            $display("[PASS] running=1 after start");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] running=%b after start, expected 1", running);
            fail_count = fail_count + 1;
        end

        // Count down for 4 cycles (counter: 5->4->3->2->1, expired on transition from 1)
        // Cycle 1: counter goes 5->4
        @(posedge clk); #1;
        if (running === 1'b1 && expired === 1'b0) begin
            $display("[PASS] Countdown cycle 1: running=1, expired=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 1: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Cycle 2: counter 4->3
        @(posedge clk); #1;
        // Cycle 3: counter 3->2
        @(posedge clk); #1;

        if (running === 1'b1 && expired === 1'b0) begin
            $display("[PASS] Countdown cycle 3: running=1, expired=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 3: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Cycle 4: counter 2->1
        @(posedge clk); #1;
        if (running === 1'b1 && expired === 1'b0) begin
            $display("[PASS] Countdown cycle 4: running=1, expired=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 4: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Cycle 5: counter 1->0, expired should pulse
        @(posedge clk); #1;
        if (expired === 1'b1 && running === 1'b0) begin
            $display("[PASS] Timer expired after 5 cycles: expired=1, running=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After 5 cycles: running=%b, expired=%b (expected 0,1)", running, expired);
            fail_count = fail_count + 1;
        end

        // Next cycle: expired should be 0
        @(posedge clk); #1;
        if (expired === 1'b0 && running === 1'b0) begin
            $display("[PASS] expired=0 one cycle after expiration");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After expiration: running=%b, expired=%b (expected 0,0)", running, expired);
            fail_count = fail_count + 1;
        end

        // Start timer with period=3
        period = 8'd3;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        if (running === 1'b1) begin
            $display("[PASS] running=1 after second start (period=3)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] running=%b, expected 1", running);
            fail_count = fail_count + 1;
        end

        // 3->2
        @(posedge clk); #1;
        // 2->1
        @(posedge clk); #1;
        // 1->0 expired
        @(posedge clk); #1;

        if (expired === 1'b1 && running === 1'b0) begin
            $display("[PASS] Timer expired after 3 cycles");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After 3 cycles: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Test restart during running
        @(posedge clk); #1;
        period = 8'd4;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Running with counter=4, count 1 cycle (4->3)
        @(posedge clk); #1;

        // Now restart with period=2
        period = 8'd2;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        if (running === 1'b1) begin
            $display("[PASS] running=1 after mid-run restart");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] running=%b after restart, expected 1", running);
            fail_count = fail_count + 1;
        end

        // 2->1
        @(posedge clk); #1;
        // 1->0 expired
        @(posedge clk); #1;

        if (expired === 1'b1 && running === 1'b0) begin
            $display("[PASS] Timer expired after restart with period=2");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After restart: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Test period=1 (should expire immediately after 1 cycle)
        @(posedge clk); #1;
        period = 8'd1;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Counter loaded with 1, next cycle: 1->0 expired
        @(posedge clk); #1;
        if (expired === 1'b1 && running === 1'b0) begin
            $display("[PASS] Timer expired with period=1 after 1 cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] period=1: running=%b, expired=%b", running, expired);
            fail_count = fail_count + 1;
        end

        // Test reset while running
        period = 8'd10;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        if (running === 1'b0 && expired === 1'b0) begin
            $display("[PASS] running=0, expired=0 after reset while running");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-run reset: running=%b, expired=%b", running, expired);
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
