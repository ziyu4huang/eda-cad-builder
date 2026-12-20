`timescale 1ns/1ps

module tb_pulse_generator;

    reg clk, rst, signal_in;
    wire pulse_out;

    pulse_generator uut(.clk(clk), .rst(rst), .signal_in(signal_in), .pulse_out(pulse_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; signal_in = 0;
        #20;
        rst = 0;

        // Cycle 1: signal_in=0, prev=0, no pulse
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse when signal_in stays 0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse when signal_in stays 0, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 2: Rising edge 0->1. After posedge: pulse_out<=1&~0=1, prev<=1
        signal_in = 1;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Pulse detected on rising edge (0->1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse on rising edge, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 3: signal_in=1, prev=1. pulse_out<=1&~1=0
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse when signal_in stays 1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse when signal_in stays 1, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 4: signal_in still 1, prev=1. No pulse.
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] Still no pulse when signal_in stays 1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 5: Falling edge 1->0. pulse_out<=0&~1=0
        signal_in = 0;
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse on falling edge (1->0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse on falling edge, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 6: signal_in=0, prev=0. No pulse.
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse when signal_in stays 0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 7: Second rising edge 0->1. Pulse expected.
        signal_in = 1;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Pulse detected on second rising edge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse on second rising edge, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 8: Pulse should be gone (signal stays 1)
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] Pulse correctly lasts only one cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse should have ended, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 9: Drop to 0
        signal_in = 0;
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse on fall after held high");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 10: Rapid toggle back to 1 (rising edge)
        signal_in = 1;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Pulse on rapid toggle rising edge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse on rapid toggle, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 11: Drop to 0 again
        signal_in = 0;
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse on falling edge (rapid)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 12: Rise to 1 again
        signal_in = 1;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Pulse on another rapid rising edge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Cycle 13: Stay at 1
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] Pulse gone after one cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Test reset while signal_in=1: reset clears prev and pulse_out
        rst = 1;
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] pulse_out=0 during reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse_out=0 during reset, got %b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Release reset with signal_in still 1: prev=0, signal_in=1 -> pulse
        rst = 0;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Pulse detected after reset released (prev=0, signal_in=1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse after reset release, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Next cycle: prev catches up, no pulse
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse after prev caught up post-reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        // Additional: drop signal_in to 0, then rise again
        signal_in = 0;
        #10;
        if (pulse_out === 1'b0) begin
            $display("[PASS] No pulse on fall after reset test");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected no pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        signal_in = 1;
        #10;
        if (pulse_out === 1'b1) begin
            $display("[PASS] Final rising edge pulse detected");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Expected pulse, got pulse_out=%b", pulse_out);
            fail_count = fail_count + 1;
        end

        #10;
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
