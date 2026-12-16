`timescale 1ns/1ps

module tb_nshot_pulse;

    reg clk, rst, trigger;
    wire pulse_out, active;

    nshot_pulse uut(.clk(clk), .rst(rst), .trigger(trigger), .pulse_out(pulse_out), .active(active));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; trigger = 0;
        #20;
        rst = 0;

        // After reset, idle state
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Idle after reset: pulse_out=0, active=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // No trigger, should remain idle
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Still idle with no trigger");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] pulse_out=%b, active=%b, expected 0,0", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Rising edge of trigger: pulse starts
        trigger = 1;
        #10;
        // After this posedge: rising edge detected, pulse starts
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Pulse cycle 1: pulse_out=1, active=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse cycle 1: pulse_out=%b, active=%b, expected 1,1", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Keep trigger high (should not affect, already active)
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Pulse cycle 2: pulse_out=1, active=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse cycle 2: pulse_out=%b, active=%b, expected 1,1", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Drop trigger during active (no effect)
        trigger = 0;
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Pulse cycle 3: pulse_out=1, active=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse cycle 3: pulse_out=%b, active=%b, expected 1,1", pulse_out, active);
            fail_count = fail_count + 1;
        end

        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Pulse cycle 4: pulse_out=1, active=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Pulse cycle 4: pulse_out=%b, active=%b, expected 1,1", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // After 4 cycles, should return to idle
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Back to idle after 4 pulses");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After pulse: pulse_out=%b, active=%b, expected 0,0", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Verify still idle
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Still idle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] pulse_out=%b, active=%b, expected 0,0", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Second trigger: rising edge 0->1
        trigger = 1;
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Second trigger: pulse cycle 1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Second trigger cycle 1: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        trigger = 0;
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Second trigger: pulse cycle 2");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Second trigger cycle 2: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Try trigger during active (0->1 edge while active, should be ignored)
        trigger = 1;
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Second trigger: pulse cycle 3 (retrigger ignored)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Second trigger cycle 3: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        trigger = 0;
        #10;
        if (pulse_out === 1'b1 && active === 1'b1) begin
            $display("[PASS] Second trigger: pulse cycle 4");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Second trigger cycle 4: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Should go idle
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Back to idle after second pulse train");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After second pulse: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Test: trigger held high after pulse completes should not re-trigger
        trigger = 1;
        #10; // Rising edge 0->1 detected, pulse starts (cycle 1)
        #10; // cycle 2
        #10; // cycle 3
        #10; // cycle 4
        #10; // pulse ends, back to idle
        // Now trigger is still high, prev_trigger=1. Should stay idle.
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Idle after pulse completes with trigger held high");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] pulse_out=%b, active=%b after pulse with trigger high", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // One more cycle: still idle (trigger high but no rising edge)
        #10;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] No re-trigger while trigger held high");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] pulse_out=%b, active=%b when trigger held high", pulse_out, active);
            fail_count = fail_count + 1;
        end

        // Test reset during active pulse
        trigger = 0;
        #10;
        trigger = 1;
        #10; // pulse starts
        #10; // cycle 2
        rst = 1;
        #10;
        rst = 0;
        if (pulse_out === 1'b0 && active === 1'b0) begin
            $display("[PASS] Reset during active: pulse_out=0, active=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset during active: pulse_out=%b, active=%b", pulse_out, active);
            fail_count = fail_count + 1;
        end

        trigger = 0;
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
