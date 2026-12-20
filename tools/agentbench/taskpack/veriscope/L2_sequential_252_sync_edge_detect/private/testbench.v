`timescale 1ns/1ps

module tb_sync_edge_detect;

    reg clk, rst, async_in;
    wire sync_out, rising, falling;

    sync_edge_detect uut(.clk(clk), .rst(rst), .async_in(async_in),
                          .sync_out(sync_out), .rising(rising), .falling(falling));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_sync;
        input exp_rising;
        input exp_falling;
        input [255:0] msg;
        begin
            if (sync_out === exp_sync && rising === exp_rising && falling === exp_falling) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: sync=%b(exp %b) rising=%b(exp %b) falling=%b(exp %b)",
                         msg, sync_out, exp_sync, rising, exp_rising, falling, exp_falling);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; async_in = 0;
        #20;
        rst = 0;

        #10;
        check(1'b0, 1'b0, 1'b0, "all zero after reset");

        // ====== Test 1: Assert async_in, observe sync with 2-cycle delay ======
        async_in = 1;
        // Cycle 1: stage1<=1, stage2 still 0, prev still 0
        #10;
        check(1'b0, 1'b0, 1'b0, "async=1 cycle1: sync=0, no edges");

        // Cycle 2: stage2<=1 (from stage1), prev<=0
        #10;
        check(1'b1, 1'b0, 1'b0, "async=1 cycle2: sync=1, rising not yet registered");

        // Cycle 3: prev<=1, rising<=1&~0=1
        #10;
        check(1'b1, 1'b1, 1'b0, "async=1 cycle3: rising pulse detected");

        // Cycle 4: rising<=1&~1=0 (pulse clears)
        #10;
        check(1'b1, 1'b0, 1'b0, "async=1 cycle4: rising pulse cleared, sync stable");

        // ====== Test 2: Deassert async_in, observe falling edge ======
        async_in = 0;
        // Cycle 1: stage1<=0, stage2=1, prev=1
        #10;
        check(1'b1, 1'b0, 1'b0, "async=0 cycle1: sync still 1");

        // Cycle 2: stage2<=0 (from stage1=0), prev<=1
        #10;
        check(1'b0, 1'b0, 1'b0, "async=0 cycle2: sync=0, falling not yet registered");

        // Cycle 3: prev<=0, falling<=~0&1=1
        #10;
        check(1'b0, 1'b0, 1'b1, "async=0 cycle3: falling pulse detected");

        // Cycle 4: falling clears
        #10;
        check(1'b0, 1'b0, 1'b0, "async=0 cycle4: falling pulse cleared");

        // ====== Test 3: Short pulse on async_in (1 cycle wide) ======
        async_in = 1;
        #10;
        async_in = 0;
        // After cycle: stage1=0(sampled 1 but now 0 assigned after posedge)
        // Wait - async_in changes to 0 AFTER the posedge captured it as 1
        // At posedge: stage1<=1 (async_in was 1 before posedge)
        // Then async_in goes to 0 at same time as posedge...
        // Actually #10 from start of async_in=1. So posedge sees async_in=1.
        // Then async_in=0 happens at same time as the check.
        check(1'b0, 1'b0, 1'b0, "short pulse: after 1 posedge, sync still 0");

        // Next posedge: stage1<=0 (async_in=0), stage2<=1 (from old stage1=1)
        #10;
        check(1'b1, 1'b0, 1'b0, "short pulse: sync=1 (stage2 got the 1)");

        // Next: stage1<=0, stage2<=0 (from stage1=0), prev<=1, rising<=1&~0=1
        #10;
        check(1'b0, 1'b1, 1'b0, "short pulse: sync=0 (passed), rising pulse");

        // Next: prev<=0, rising<=0, falling<=~0&1... wait
        // stage2=0, prev<=stage2_old=0, rising<=stage2 & ~prev = 0&~1=0, falling<=~0&1=1
        #10;
        check(1'b0, 1'b0, 1'b1, "short pulse: falling pulse (trailing edge)");

        // Clear
        #10;
        check(1'b0, 1'b0, 1'b0, "short pulse: all cleared");

        // ====== Test 4: Multiple toggles ======
        async_in = 1;
        #10; #10;
        // After 2 cycles: sync_out should be 1
        check(1'b1, 1'b0, 1'b0, "toggle test: sync=1 after 2 cycles of async=1");

        async_in = 0;
        #10; #10;
        check(1'b0, 1'b0, 1'b0, "toggle test: sync=0 after 2 cycles of async=0");

        // ====== Test 5: Reset while signals are active ======
        async_in = 1;
        #10; #10; #10; #10;
        // sync_out should be 1 now, rising pulse has cleared
        check(1'b1, 1'b0, 1'b0, "before reset: sync=1");

        rst = 1;
        #10;
        check(1'b0, 1'b0, 1'b0, "reset clears all outputs");
        rst = 0;

        // After reset, async_in still 1, need 2 cycles to propagate
        #10;
        check(1'b0, 1'b0, 1'b0, "1 cycle after reset: sync=0");

        #10;
        check(1'b1, 1'b0, 1'b0, "2 cycles after reset: sync=1");

        #10;
        check(1'b1, 1'b1, 1'b0, "3 cycles after reset: rising pulse");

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
