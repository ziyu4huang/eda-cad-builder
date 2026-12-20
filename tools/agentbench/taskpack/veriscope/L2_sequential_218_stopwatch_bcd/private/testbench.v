`timescale 1ns/1ps

module tb_stopwatch_bcd;

    reg clk, rst, enable, clear;
    wire [3:0] tens, ones;
    wire overflow;

    stopwatch_bcd uut(.clk(clk), .rst(rst), .enable(enable),
                       .clear(clear), .tens(tens), .ones(ones),
                       .overflow(overflow));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [3:0] exp_tens;
        input [3:0] exp_ones;
        input       exp_overflow;
        input [255:0] msg;
        begin
            if (tens === exp_tens && ones === exp_ones && overflow === exp_overflow) begin
                $display("[PASS] %0s: tens=%0d ones=%0d overflow=%b", msg, tens, ones, overflow);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: tens=%0d ones=%0d overflow=%b, expected tens=%0d ones=%0d overflow=%b",
                         msg, tens, ones, overflow, exp_tens, exp_ones, exp_overflow);
                fail_count = fail_count + 1;
            end
        end
    endtask

    integer i;
    integer exp_t, exp_o;

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0; clear = 0;
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "after reset");

        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "held in reset");

        // ====== Release reset, enable counting ======
        rst = 0;
        enable = 1;

        // Count from 0 to 12, verify each step (BCD correctness)
        // After reset tens=0 ones=0. First posedge with enable -> ones=1
        @(posedge clk); #1;
        check(4'd0, 4'd1, 1'b0, "count=01");

        @(posedge clk); #1;
        check(4'd0, 4'd2, 1'b0, "count=02");

        @(posedge clk); #1;
        check(4'd0, 4'd3, 1'b0, "count=03");

        @(posedge clk); #1;
        check(4'd0, 4'd4, 1'b0, "count=04");

        @(posedge clk); #1;
        check(4'd0, 4'd5, 1'b0, "count=05");

        @(posedge clk); #1;
        check(4'd0, 4'd6, 1'b0, "count=06");

        @(posedge clk); #1;
        check(4'd0, 4'd7, 1'b0, "count=07");

        @(posedge clk); #1;
        check(4'd0, 4'd8, 1'b0, "count=08");

        @(posedge clk); #1;
        check(4'd0, 4'd9, 1'b0, "count=09");

        // ones=9 -> wraps to 0, tens increments to 1
        @(posedge clk); #1;
        check(4'd1, 4'd0, 1'b0, "count=10 (BCD rollover)");

        @(posedge clk); #1;
        check(4'd1, 4'd1, 1'b0, "count=11");

        @(posedge clk); #1;
        check(4'd1, 4'd2, 1'b0, "count=12");

        // ====== Test enable=0 holds value ======
        enable = 0;
        @(posedge clk); #1;
        check(4'd1, 4'd2, 1'b0, "count held at 12 (enable=0)");

        @(posedge clk); #1;
        check(4'd1, 4'd2, 1'b0, "count still 12 (enable=0 cycle 2)");

        // ====== Test clear ======
        clear = 1;
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "count cleared to 00");

        clear = 0;

        // After clear, count should stay at 00 with enable=0
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "count stays 00 after clear (enable=0)");

        // ====== Count to 99 and verify overflow ======
        enable = 1;

        // Count from 00 to 99 = 99 cycles
        // We already verified up to 12 individually. Now fast-forward.
        // After enabling, first tick goes to 01. We need 99 ticks to reach 99.
        repeat (98) @(posedge clk);
        // We should now be at count=98
        @(posedge clk); #1;
        // That was tick 99 -> count should be 99
        check(4'd9, 4'd9, 1'b0, "count=99 (no overflow yet)");

        // Next tick: 99 -> 00 with overflow
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b1, "count=00 with overflow pulse");

        // Overflow should clear on next cycle (count goes to 01)
        @(posedge clk); #1;
        check(4'd0, 4'd1, 1'b0, "count=01 overflow cleared");

        // ====== Continue counting, verify no spurious overflow ======
        @(posedge clk); #1;
        check(4'd0, 4'd2, 1'b0, "count=02 no overflow");

        // ====== Test clear while counting ======
        // Keep counting a bit more
        repeat (5) @(posedge clk);  // now at 07
        @(posedge clk); #1;
        check(4'd0, 4'd8, 1'b0, "count=08 before clear");

        clear = 1;
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "count cleared to 00 while enabled");
        clear = 0;

        // Resume counting
        @(posedge clk); #1;
        check(4'd0, 4'd1, 1'b0, "count=01 after clear, resume");

        // ====== Test rst overrides enable ======
        rst = 1;
        enable = 1;
        @(posedge clk); #1;
        check(4'd0, 4'd0, 1'b0, "rst overrides enable");
        rst = 0;

        // ====== Count through another BCD boundary (19->20) ======
        // Currently at 00, enable is on
        repeat (19) @(posedge clk);
        @(posedge clk); #1;
        check(4'd2, 4'd0, 1'b0, "count=20 (tens boundary)");

        // ====== Verify count at 29->30 boundary ======
        repeat (9) @(posedge clk);
        @(posedge clk); #1;
        check(4'd3, 4'd0, 1'b0, "count=30 (tens boundary)");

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
