`timescale 1ns/1ps

module tb_synchronizer_2ff;

    reg clk, rst;
    reg async_in;
    wire sync_out;

    synchronizer_2ff uut(.clk(clk), .rst(rst), .async_in(async_in),
                         .sync_out(sync_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_sync;
        input [255:0] msg;
        begin
            if (sync_out === exp_sync) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: sync_out=%b, expected %b", msg, sync_out, exp_sync);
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
        check(1'b0, "sync_out=0 after reset");

        // ====== Test 1: Assert async_in, verify 2-cycle delay ======
        async_in = 1;
        // Cycle 1: stage1 samples 1, stage2 still 0
        #10;
        check(1'b0, "cycle 1 after assert: sync_out still 0 (1-stage delay)");

        // Cycle 2: stage2 samples stage1=1
        #10;
        check(1'b1, "cycle 2 after assert: sync_out=1 (2-cycle latency)");

        // Cycle 3: stays high
        #10;
        check(1'b1, "cycle 3: sync_out=1 stable");

        // ====== Test 2: Deassert async_in, verify 2-cycle delay ======
        async_in = 0;
        // Cycle 1: stage1 samples 0, stage2 still 1
        #10;
        check(1'b1, "cycle 1 after deassert: sync_out still 1");

        // Cycle 2: stage2 samples stage1=0
        #10;
        check(1'b0, "cycle 2 after deassert: sync_out=0");

        // ====== Test 3: Short pulse (1 cycle wide) ======
        async_in = 1;
        #10;
        async_in = 0;
        // After this clock: stage1=0, stage2=1 (stage1 was 1 from previous cycle)
        // Wait, let's be precise. async_in went high before posedge, so stage1 latched 1.
        // Then async_in goes low. Next posedge: stage1 latches 0, stage2 latches 1.
        check(1'b0, "short pulse: after 1 cycle, sync_out still 0");

        #10;
        check(1'b1, "short pulse: sync_out=1 (stage2 got the 1)");

        #10;
        check(1'b0, "short pulse: sync_out=0 (pulse passed through)");

        // ====== Test 4: Toggling input ======
        async_in = 1;
        #10;
        check(1'b0, "toggle: async=1, sync_out=0 (delay)");

        async_in = 0;
        #10;
        check(1'b1, "toggle: async=0, sync_out=1 (seeing previous 1)");

        async_in = 1;
        #10;
        check(1'b0, "toggle: async=1, sync_out=0 (seeing previous 0)");

        async_in = 0;
        #10;
        check(1'b1, "toggle: async=0, sync_out=1 (seeing previous 1)");

        // Hold low
        #10;
        check(1'b0, "hold low: sync_out=0");

        #10;
        check(1'b0, "hold low: sync_out=0 stable");

        // ====== Test 5: Reset while input is high ======
        async_in = 1;
        #10;
        #10;
        check(1'b1, "sync_out=1 before reset");

        rst = 1;
        #10;
        rst = 0;
        check(1'b0, "sync_out=0 after reset (despite async_in=1)");

        // After reset release, takes 2 cycles again
        #10;
        check(1'b0, "1 cycle after reset release: sync_out=0");

        #10;
        check(1'b1, "2 cycles after reset release: sync_out=1");

        // ====== Test 6: Longer steady state ======
        async_in = 0;
        #10; #10;
        check(1'b0, "steady low: sync_out=0");

        async_in = 1;
        #10; #10;
        check(1'b1, "steady high: sync_out=1");

        #10; #10;
        check(1'b1, "sustained high: sync_out=1");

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
