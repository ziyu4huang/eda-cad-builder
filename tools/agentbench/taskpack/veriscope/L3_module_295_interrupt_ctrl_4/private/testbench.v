`timescale 1ns/1ps

module tb_interrupt_ctrl_4;

    reg clk;
    reg rst;
    reg [3:0] irq;
    reg [3:0] ack;
    reg [3:0] mask;
    wire [3:0] pending;
    wire irq_out;

    interrupt_ctrl_4 uut (
        .clk(clk),
        .rst(rst),
        .irq(irq),
        .ack(ack),
        .mask(mask),
        .pending(pending),
        .irq_out(irq_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [3:0] exp_pending;
        input exp_irq_out;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (pending === exp_pending && irq_out === exp_irq_out) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pending=%b (exp %b), irq_out=%b (exp %b)",
                         test_num, test_desc, pending, exp_pending, irq_out, exp_irq_out);
            end
        end
    endtask

    initial begin
        $display("Testing Edge-Triggered Interrupt Controller...");

        // Initialize
        rst = 1; irq = 4'b0; ack = 4'b0; mask = 4'b1111;
        @(posedge clk); @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "After reset release");

        // Test 1: Single interrupt on source 0
        irq = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "IRQ 0 rising edge");

        // IRQ stays high, no new edge
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "IRQ 0 still high, pending stays");

        // Test 2: Acknowledge IRQ 0
        ack = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "ACK IRQ 0");
        ack = 4'b0000;

        // Test 3: IRQ 0 already high, no new edge
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "IRQ 0 still high, no new edge");

        // Test 4: Release IRQ 0, then re-trigger
        irq = 4'b0000;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "IRQ 0 released");

        irq = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "IRQ 0 re-triggered");
        ack = 4'b0001;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 5: Multiple simultaneous interrupts
        irq = 4'b1010;
        @(posedge clk);
        #1;
        check(4'b1010, 1'b1, "IRQ 1 and 3 simultaneous");

        // Test 6: ACK one, keep the other
        ack = 4'b0010;
        @(posedge clk);
        #1;
        check(4'b1000, 1'b1, "ACK IRQ 1, IRQ 3 still pending");
        ack = 4'b0000;

        // Test 7: ACK remaining
        ack = 4'b1000;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "ACK IRQ 3");
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 8: Masked interrupt should not set pending
        mask = 4'b1110;  // Mask out IRQ 0
        irq = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "IRQ 0 masked, not pending");
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 9: Unmasked interrupt goes through
        irq = 4'b0010;
        @(posedge clk);
        #1;
        check(4'b0010, 1'b1, "IRQ 1 unmasked, sets pending");
        ack = 4'b0010;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 10: Masking a pending interrupt hides irq_out but keeps pending
        mask = 4'b1111;
        irq = 4'b0100;
        @(posedge clk);
        #1;
        check(4'b0100, 1'b1, "IRQ 2 sets pending");

        mask = 4'b1011;  // Mask IRQ 2
        #1;
        check(4'b0100, 1'b0, "IRQ 2 masked, irq_out=0 but still pending");

        // Unmask it again
        mask = 4'b1111;
        #1;
        check(4'b0100, 1'b1, "IRQ 2 unmasked, irq_out=1 again");

        ack = 4'b0100;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 11: All 4 interrupts at once
        irq = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b1111, 1'b1, "All 4 IRQs triggered");

        // ACK all at once
        ack = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "All 4 ACKed");
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 12: Simultaneous edge and ACK on same bit (ACK wins)
        irq = 4'b0001;
        @(posedge clk);  // sets pending[0]
        #1;
        check(4'b0001, 1'b1, "IRQ 0 pending before sim edge+ack test");
        irq = 4'b0000;
        @(posedge clk);  // clear irq_prev
        #1;

        // Now trigger rising edge and ack simultaneously
        irq = 4'b0001;
        ack = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "Simultaneous edge and ACK, ACK wins");
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 13: Reset clears all pending
        irq = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b1111, 1'b1, "All pending before reset");
        rst = 1;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "Reset clears all pending");
        rst = 0;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 14: Selective masking with multiple IRQs
        mask = 4'b0101;  // Only IRQ 0 and 2 enabled
        irq = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b0101, 1'b1, "Selective mask: only IRQ 0,2 pending");
        ack = 4'b1111;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Test 15: IRQ that is low does not trigger
        mask = 4'b1111;
        irq = 4'b0000;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "No IRQ, no pending");

        // Test 16: Partial ack
        irq = 4'b1100;
        @(posedge clk);
        #1;
        irq = 4'b0000;
        @(posedge clk);
        #1;
        check(4'b1100, 1'b1, "IRQ 2,3 pending");
        ack = 4'b0100;
        @(posedge clk);
        #1;
        check(4'b1000, 1'b1, "Only IRQ 3 remains pending");
        ack = 4'b1000;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "All cleared");
        ack = 4'b0000;
        @(posedge clk);
        #1;

        // Test 17: ACK without pending (should be no-op)
        ack = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "ACK with nothing pending");
        ack = 4'b0000;

        // Test 18: Level held, re-edge after release
        irq = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "First edge IRQ 0");
        // Hold for several cycles
        @(posedge clk);
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "Held high, still pending");
        // Release and re-trigger
        irq = 4'b0000;
        ack = 4'b0001;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        @(posedge clk);
        #1; irq = 4'b0001;
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "Re-triggered IRQ 0");
        irq = 4'b0000;
        ack = 4'b0001;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        @(posedge clk);
        #1;

        // Test 19: Mask = 0 disables all
        mask = 4'b0000;
        irq = 4'b1111;
        @(posedge clk);
        #1;
        check(4'b0000, 1'b0, "All masked, no pending");
        irq = 4'b0000;
        mask = 4'b1111;
        @(posedge clk);
        #1;

        // Test 20: Sequential triggering
        irq[0] = 1;
        @(posedge clk);
        #1;
        check(4'b0001, 1'b1, "Sequential: IRQ 0");
        irq[1] = 1;
        @(posedge clk);
        #1;
        check(4'b0011, 1'b1, "Sequential: IRQ 0,1");
        irq[2] = 1;
        @(posedge clk);
        #1;
        check(4'b0111, 1'b1, "Sequential: IRQ 0,1,2");
        irq[3] = 1;
        @(posedge clk);
        #1;
        check(4'b1111, 1'b1, "Sequential: all 4");
        ack = 4'b1111;
        @(posedge clk);
        #1;
        ack = 4'b0000;
        irq = 4'b0000;
        @(posedge clk);
        #1;

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

    // Timeout
    initial begin
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
