`timescale 1ns/1ps

module tb_morse_sos;

    reg clk, rst, start;
    wire morse_out, busy;

    morse_sos uut(.clk(clk), .rst(rst), .start(start), .morse_out(morse_out), .busy(busy));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Expected SOS pattern (27 cycles):
    // S:   1,0,1,0,1  (dot,gap,dot,gap,dot)
    // gap: 0,0,0       (letter gap)
    // O:   1,1,1,0,1,1,1,0,1,1,1  (dash,gap,dash,gap,dash)
    // gap: 0,0,0       (letter gap)
    // S:   1,0,1,0,1  (dot,gap,dot,gap,dot)

    initial begin
        // Reset
        rst = 1; start = 0;
        #20;
        rst = 0;

        // Verify idle state
        #10;
        if (busy === 1'b0 && morse_out === 1'b0) begin
            $display("[PASS] Idle state: busy=0, morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Idle: busy=%b, morse_out=%b, expected 0,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        // Pulse start
        start = 1;
        #10;
        start = 0;

        // Now verify all 27 cycles of the SOS pattern
        // Cycle 0: S dot1 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 0: S dot1 morse_out=1, busy=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 0: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 1: S gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 1: S element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 1: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 2: S dot2 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 2: S dot2 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 2: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 3: S gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 3: S element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 3: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 4: S dot3 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 4: S dot3 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 4: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 5: letter gap 1 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 5: letter gap 1 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 5: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 6: letter gap 2 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 6: letter gap 2 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 6: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 7: letter gap 3 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 7: letter gap 3 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 7: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 8: O dash1-1 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 8: O dash1 cycle1 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 8: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 9: O dash1-2 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 9: O dash1 cycle2 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 9: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 10: O dash1-3 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 10: O dash1 cycle3 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 10: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 11: O element gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 11: O element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 11: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 12: O dash2-1 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 12: O dash2 cycle1 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 12: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 13: O dash2-2 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 13: O dash2 cycle2 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 13: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 14: O dash2-3 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 14: O dash2 cycle3 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 14: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 15: O element gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 15: O element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 15: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 16: O dash3-1 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 16: O dash3 cycle1 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 16: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 17: O dash3-2 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 17: O dash3 cycle2 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 17: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 18: O dash3-3 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 18: O dash3 cycle3 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 18: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 19: letter gap 1 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 19: letter gap 1 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 19: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 20: letter gap 2 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 20: letter gap 2 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 20: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 21: letter gap 3 (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 21: letter gap 3 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 21: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 22: S dot1 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 22: S dot1 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 22: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 23: S gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 23: S element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 23: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 24: S dot2 (morse_out=1)
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 24: S dot2 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 24: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 25: S gap (morse_out=0)
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Cycle 25: S element gap morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 25: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // Cycle 26: S dot3 (morse_out=1) - last cycle of pattern
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] Cycle 26: S dot3 morse_out=1 (last cycle)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Cycle 26: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        #10;
        // After pattern completes, should be idle
        if (busy === 1'b0 && morse_out === 1'b0) begin
            $display("[PASS] Back to idle after SOS complete");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After SOS: busy=%b, morse_out=%b, expected 0,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        // Test: start ignored during busy
        start = 1;
        #10;
        start = 0;
        // Should now be transmitting cycle 0 again
        if (busy === 1'b1 && morse_out === 1'b1) begin
            $display("[PASS] New SOS started: cycle 0 morse_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] New start: busy=%b, morse_out=%b, expected 1,1", busy, morse_out);
            fail_count = fail_count + 1;
        end

        // Pulse start during busy (should be ignored)
        start = 1;
        #10;
        start = 0;
        // Should be at cycle 1 (gap), not restarted
        if (busy === 1'b1 && morse_out === 1'b0) begin
            $display("[PASS] Start ignored during busy: cycle 1 morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] During busy: busy=%b, morse_out=%b, expected 1,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

        // Test reset mid-transmission
        #20;
        rst = 1;
        #10;
        rst = 0;
        if (busy === 1'b0 && morse_out === 1'b0) begin
            $display("[PASS] Reset aborts transmission: busy=0, morse_out=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: busy=%b, morse_out=%b, expected 0,0", busy, morse_out);
            fail_count = fail_count + 1;
        end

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
