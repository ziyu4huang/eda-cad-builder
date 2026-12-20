`timescale 1ns/1ps

module tb_watchdog_timer;

    reg clk, rst, kick;
    reg [7:0] timeout_val;
    wire expired;

    watchdog_timer uut(.clk(clk), .rst(rst), .kick(kick),
                       .timeout_val(timeout_val), .expired(expired));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_expired;
        input [255:0] msg;
        begin
            if (expired === exp_expired) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: expired=%b, expected %b", msg, expired, exp_expired);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Test 1: Basic expiration with timeout=5 ======
        rst = 1; kick = 0; timeout_val = 8'd5;
        #20;
        rst = 0;

        // After reset: counter=5, expired=0
        // Cycle 1: counter 5->4
        #10;
        check(1'b0, "expired=0 after reset (counter=4)");

        // Cycle 2: counter 4->3
        #10;
        check(1'b0, "expired=0, counter=3");

        // Cycle 3: counter 3->2
        #10;
        check(1'b0, "expired=0, counter=2");

        // Cycle 4: counter 2->1
        #10;
        check(1'b0, "expired=0, counter=1");

        // Cycle 5: counter 1->0
        #10;
        check(1'b0, "expired=0, counter=0 (not yet expired)");

        // Cycle 6: counter==0 detected, expired<=1
        #10;
        check(1'b1, "expired=1 after countdown completed");

        // Expired should stay high
        #10;
        check(1'b1, "expired=1 stays high (cycle 1)");

        #10;
        check(1'b1, "expired=1 stays high (cycle 2)");

        // ====== Test 2: Kick clears expired and reloads ======
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after kick from expired state");

        // Let it count down again (5 cycles to reach 0, +1 to detect)
        repeat (5) #10;
        check(1'b0, "expired=0 after 5 cycles post-kick (counter=0)");

        #10;
        check(1'b1, "expired=1 after second timeout");

        // ====== Test 3: Kick before expiration prevents it ======
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after kick (restart timer)");

        // Wait 3 cycles (counter goes 5->4->3->2)
        repeat (3) #10;
        check(1'b0, "expired=0 at counter=2 (kick before timeout)");

        // Kick again, reloads to 5
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after preventive kick");

        // Wait 3 more cycles
        repeat (3) #10;
        check(1'b0, "expired=0 still running after preventive kick");

        // ====== Test 4: Reset from running state ======
        rst = 1;
        #10;
        rst = 0;
        check(1'b0, "expired=0 after reset from running state");

        // ====== Test 5: Shorter timeout=3 ======
        timeout_val = 8'd3;
        kick = 1;
        #10;
        kick = 0;

        // Cycle 1: 3->2
        #10;
        check(1'b0, "expired=0 at counter=2 (timeout=3)");

        // Cycle 2: 2->1
        #10;
        check(1'b0, "expired=0 at counter=1 (timeout=3)");

        // Cycle 3: 1->0
        #10;
        check(1'b0, "expired=0 at counter=0 (timeout=3)");

        // Cycle 4: detect 0, expired
        #10;
        check(1'b1, "expired=1 after timeout=3 countdown");

        // ====== Test 6: Reset clears expired ======
        rst = 1;
        #10;
        rst = 0;
        check(1'b0, "expired=0 after reset from expired state");

        // ====== Test 7: timeout_val=1 ======
        timeout_val = 8'd1;
        kick = 1;
        #10;
        kick = 0;

        // Cycle 1: 1->0
        #10;
        check(1'b0, "expired=0 at counter=0 (timeout=1)");

        // Cycle 2: detect 0
        #10;
        check(1'b1, "expired=1 after timeout=1 countdown");

        // ====== Test 8: timeout_val=0 (immediate expiration) ======
        timeout_val = 8'd0;
        kick = 1;
        #10;
        kick = 0;

        // Counter loaded with 0, next cycle detects 0
        #10;
        check(1'b1, "expired=1 with timeout=0 (immediate)");

        // ====== Test 9: Repeated kicks keep timer alive ======
        timeout_val = 8'd4;
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after kick (repeated kick test)");

        // Kick every 3 cycles (before timeout=4 expires)
        repeat (3) #10;
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after 1st periodic kick");

        repeat (3) #10;
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after 2nd periodic kick");

        repeat (3) #10;
        kick = 1;
        #10;
        kick = 0;
        check(1'b0, "expired=0 after 3rd periodic kick");

        // Now stop kicking and let it expire
        repeat (4) #10;
        check(1'b0, "expired=0 at counter=0 (last chance)");

        #10;
        check(1'b1, "expired=1 after stopping periodic kicks");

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
