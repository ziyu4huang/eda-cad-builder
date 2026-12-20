`timescale 1ns/1ps

module tb_countdown_reload;

    reg clk, rst, enable;
    reg [7:0] period;
    wire [7:0] count;
    wire tick;

    countdown_reload uut(.clk(clk), .rst(rst), .enable(enable),
                          .period(period), .count(count), .tick(tick));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_count;
        input exp_tick;
        input [255:0] msg;
        begin
            if (count === exp_count && tick === exp_tick) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d(exp %0d) tick=%b(exp %b)",
                         msg, count, exp_count, tick, exp_tick);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0; period = 8'd5;
        #20;
        rst = 0;

        #10;
        check(8'd5, 1'b0, "count=5 after reset with period=5");

        // ====== Test 1: Enable counting, period=5 ======
        enable = 1;
        #10;
        check(8'd4, 1'b0, "count=4, tick=0");
        #10;
        check(8'd3, 1'b0, "count=3, tick=0");
        #10;
        check(8'd2, 1'b0, "count=2, tick=0");
        #10;
        check(8'd1, 1'b0, "count=1, tick=0");
        #10;
        check(8'd0, 1'b0, "count=0, tick=0 (not yet reloaded)");
        #10;
        check(8'd5, 1'b1, "count=5 (reloaded), tick=1");
        #10;
        check(8'd4, 1'b0, "count=4, tick cleared (new cycle starts)");

        // Continue for second full period
        #10;
        check(8'd3, 1'b0, "2nd period: count=3");
        #10;
        check(8'd2, 1'b0, "2nd period: count=2");
        #10;
        check(8'd1, 1'b0, "2nd period: count=1");
        #10;
        check(8'd0, 1'b0, "2nd period: count=0");
        #10;
        check(8'd5, 1'b1, "2nd period: tick=1, reload to 5");

        // ====== Test 2: Disable mid-count ======
        enable = 0;
        #10;
        check(8'd5, 1'b0, "disabled: count holds at 5, tick=0");
        #10;
        check(8'd5, 1'b0, "disabled: count still 5");

        // Re-enable, should continue from where it left off
        enable = 1;
        #10;
        check(8'd4, 1'b0, "re-enabled: count=4");
        #10;
        check(8'd3, 1'b0, "re-enabled: count=3");

        // ====== Test 3: Different period (period=2) ======
        enable = 0;
        rst = 1;
        period = 8'd2;
        #20;
        rst = 0;

        #10;
        check(8'd2, 1'b0, "period=2: count=2 after reset");

        enable = 1;
        #10;
        check(8'd1, 1'b0, "period=2: count=1");
        #10;
        check(8'd0, 1'b0, "period=2: count=0");
        #10;
        check(8'd2, 1'b1, "period=2: tick=1, reload to 2");
        #10;
        check(8'd1, 1'b0, "period=2: count=1 (2nd cycle)");
        #10;
        check(8'd0, 1'b0, "period=2: count=0 (2nd cycle)");
        #10;
        check(8'd2, 1'b1, "period=2: tick=1 again (2nd cycle)");

        // ====== Test 4: period=0 (tick every cycle) ======
        enable = 0;
        rst = 1;
        period = 8'd0;
        #20;
        rst = 0;

        #10;
        check(8'd0, 1'b0, "period=0: count=0 after reset");

        enable = 1;
        #10;
        check(8'd0, 1'b1, "period=0: tick=1 (reload to 0)");
        #10;
        check(8'd0, 1'b1, "period=0: tick=1 every cycle");
        #10;
        check(8'd0, 1'b1, "period=0: tick=1 every cycle again");

        enable = 0;
        #10;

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
