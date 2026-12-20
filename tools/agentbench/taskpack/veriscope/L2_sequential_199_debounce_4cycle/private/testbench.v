`timescale 1ns/1ps

module tb_debounce_4cycle;

    reg clk, rst, noisy_in;
    wire clean_out;

    debounce_4cycle uut(.clk(clk), .rst(rst), .noisy_in(noisy_in), .clean_out(clean_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Trace of reference behavior:
    // After reset: out=0, counter=0, prev_in=0
    // When noisy_in changes from matching output, the first cycle detects the
    // transition (prev_in != noisy_in) and resets counter. Then 4 more stable
    // cycles count up 0->1->2->3, and when counter reaches 3, output updates.
    // Total: 5 posedges with stable different input => output changes on 5th edge.

    initial begin
        // Reset
        rst = 1; noisy_in = 0;
        #20;
        rst = 0;

        // After reset, clean_out should be 0
        #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] After reset: clean_out=%b (expected 0)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // === Test 1: Stable high input, output should go high after 5 cycles ===
        noisy_in = 1;

        // Cycle 1: transition detected, counter resets
        #10; #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Stable high cycle 1: clean_out=%b (expected 0, transition detect)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 1: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // Cycle 2: counter=0->1
        #9; #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Stable high cycle 2: clean_out=%b (expected 0, counter=1)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 2: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // Cycle 3: counter=1->2
        #9; #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Stable high cycle 3: clean_out=%b (expected 0, counter=2)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 3: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // Cycle 4: counter=2->3
        #9; #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Stable high cycle 4: clean_out=%b (expected 0, counter=3)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 4: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // Cycle 5: counter==3, output updates to 1
        #9; #1;
        if (clean_out === 1'b1) begin
            $display("[PASS] Stable high cycle 5: clean_out=%b (expected 1, output updated)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 5: clean_out=%b (expected 1)", clean_out);
            fail_count = fail_count + 1;
        end

        // Cycle 6: input matches output, stays high
        #9; #1;
        if (clean_out === 1'b1) begin
            $display("[PASS] Stable high cycle 6: clean_out=%b (holds at 1)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high cycle 6: clean_out=%b (expected 1)", clean_out);
            fail_count = fail_count + 1;
        end

        // === Test 2: Short glitch - go low for 2 cycles then back high ===
        // Output should stay high because glitch is too short
        noisy_in = 0;
        #10; // cycle 1 of glitch: transition detected
        #10; // cycle 2 of glitch: counter increments to 1
        noisy_in = 1; // glitch ends, back to matching output
        #10; // transition detected again (prev_in was 0, now noisy_in=1)
        #1;
        if (clean_out === 1'b1) begin
            $display("[PASS] After glitch (2 cycles low): clean_out=%b (stays 1)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After glitch (2 cycles low): clean_out=%b (expected 1)", clean_out);
            fail_count = fail_count + 1;
        end

        // Let it stabilize
        #9;

        // === Test 3: Go low for 3 cycles (not enough), then back high ===
        noisy_in = 0;
        #10; // transition detect
        #10; // counter=1
        #10; // counter=2
        noisy_in = 1; // back to high before counter reaches 3
        #10;
        #1;
        if (clean_out === 1'b1) begin
            $display("[PASS] After 3-cycle low glitch: clean_out=%b (stays 1)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After 3-cycle low glitch: clean_out=%b (expected 1)", clean_out);
            fail_count = fail_count + 1;
        end

        #9;

        // === Test 4: Stable low for enough cycles, output should go low ===
        noisy_in = 0;
        // Need 5 stable cycles for output to change
        #10; // cycle 1: transition detect
        #10; // cycle 2: counter=1
        #10; // cycle 3: counter=2
        #10; // cycle 4: counter=3
        #10; // cycle 5: counter==3, output updates to 0
        #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Stable low (5 cycles): clean_out=%b (expected 0)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable low (5 cycles): clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // === Test 5: Rapid toggling should not change output ===
        noisy_in = 1; #10;
        noisy_in = 0; #10;
        noisy_in = 1; #10;
        noisy_in = 0; #10;
        noisy_in = 1; #10;
        noisy_in = 0; #10;
        #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] After rapid toggling: clean_out=%b (stays 0)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After rapid toggling: clean_out=%b (expected 0)", clean_out);
            fail_count = fail_count + 1;
        end

        // === Test 6: Now go high and stay for 5 cycles ===
        noisy_in = 1;
        #10; // transition
        #10; // counter=1
        #10; // counter=2
        #10; // counter=3
        #10; // output updates
        #1;
        if (clean_out === 1'b1) begin
            $display("[PASS] Stable high after toggling: clean_out=%b (expected 1)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Stable high after toggling: clean_out=%b (expected 1)", clean_out);
            fail_count = fail_count + 1;
        end

        // === Test 7: Reset while output is high ===
        rst = 1;
        #10;
        rst = 0;
        noisy_in = 0;
        #1;
        if (clean_out === 1'b0) begin
            $display("[PASS] Reset clears output: clean_out=%b (expected 0)", clean_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset clears output: clean_out=%b (expected 0)", clean_out);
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
