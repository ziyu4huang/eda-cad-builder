`timescale 1ns/1ps

module tb_intc_8src;

    reg clk, rst;
    reg [7:0] irq;
    reg ack, eoi;
    reg [7:0] mask;
    wire irq_out;
    wire [2:0] irq_vector;
    wire [7:0] in_service;

    intc_8src uut (
        .clk(clk),
        .rst(rst),
        .irq(irq),
        .ack(ack),
        .eoi(eoi),
        .mask(mask),
        .irq_out(irq_out),
        .irq_vector(irq_vector),
        .in_service(in_service)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input exp_irq_out;
        input [2:0] exp_vector;
        input [7:0] exp_in_service;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (irq_out === exp_irq_out &&
                (exp_irq_out == 1'b0 || irq_vector === exp_vector) &&
                in_service === exp_in_service) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - irq_out=%b (exp %b), vector=%0d (exp %0d), in_service=%b (exp %b)",
                         test_num, test_desc, irq_out, exp_irq_out, irq_vector, exp_vector, in_service, exp_in_service);
            end
        end
    endtask

    task pulse_irq;
        input [2:0] num;
        begin
            irq[num] = 1'b1;
            @(posedge clk); #1;
            irq[num] = 1'b0;
        end
    endtask

    task pulse_ack;
        begin
            ack = 1'b1;
            @(posedge clk); #1;
            ack = 1'b0;
        end
    endtask

    task pulse_eoi;
        begin
            eoi = 1'b1;
            @(posedge clk); #1;
            eoi = 1'b0;
        end
    endtask

    initial begin
        $display("Testing 8-Source Interrupt Controller...");

        rst = 1; irq = 8'd0; ack = 0; eoi = 0; mask = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(1'b0, 3'd0, 8'd0, "Reset state");

        rst = 0;
        @(posedge clk); #1;

        // Test: Single interrupt (IRQ 3)
        pulse_irq(3);
        @(posedge clk); #1;
        check(1'b1, 3'd3, 8'd0, "IRQ 3 pending");

        // Acknowledge
        pulse_ack;
        @(posedge clk); #1;
        check(1'b0, 3'd3, 8'b00001000, "IRQ 3 in service after ack");

        // End of interrupt
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "After EOI, cleared");

        // Test: Priority - IRQ 5 and IRQ 2 both pending, IRQ 2 wins
        irq = 8'b00100100; // IRQ 2 and IRQ 5
        @(posedge clk); #1;
        irq = 8'd0;
        @(posedge clk); #1;
        check(1'b1, 3'd2, 8'd0, "IRQ 2 higher prio than 5");

        // Ack IRQ 2
        pulse_ack;
        @(posedge clk); #1;
        // IRQ 5 still pending, but IRQ 2 in service (higher prio), so IRQ 5 should not signal
        check(1'b0, 3'd5, 8'b00000100, "IRQ 2 in svc, IRQ 5 pending but lower prio");

        // EOI IRQ 2, now IRQ 5 should fire
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b1, 3'd5, 8'd0, "IRQ 5 fires after IRQ 2 EOI");

        // Ack and EOI IRQ 5
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "All clear after IRQ 5 EOI");

        // Test: Mask - IRQ 1 masked
        mask = 8'b00000010; // mask IRQ 1
        pulse_irq(1);
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "IRQ 1 masked, no signal");

        // Unmask IRQ 1
        mask = 8'd0;
        @(posedge clk); #1;
        check(1'b1, 3'd1, 8'd0, "IRQ 1 unmasked, now signals");

        // Clean up
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;

        // Test: Nested interrupts - IRQ 4 in service, IRQ 1 arrives (higher prio)
        pulse_irq(4);
        @(posedge clk); #1;
        pulse_ack;
        @(posedge clk); #1;
        // IRQ 4 in service
        check(1'b0, 3'd4, 8'b00010000, "IRQ 4 in service");

        // Higher priority IRQ 1 arrives
        pulse_irq(1);
        @(posedge clk); #1;
        check(1'b1, 3'd1, 8'b00010000, "IRQ 1 preempts IRQ 4");

        // Ack IRQ 1
        pulse_ack;
        @(posedge clk); #1;
        check(1'b0, 3'd1, 8'b00010010, "IRQ 1 and 4 both in service");

        // EOI IRQ 1 (highest priority in service)
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'b00010000, "IRQ 1 done, IRQ 4 still in svc");

        // EOI IRQ 4
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "All done");

        // Test: IRQ 0 (highest priority)
        pulse_irq(0);
        @(posedge clk); #1;
        check(1'b1, 3'd0, 8'd0, "IRQ 0 highest priority");
        pulse_ack;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'b00000001, "IRQ 0 in service");
        pulse_eoi;
        @(posedge clk); #1;

        // Test: IRQ 7 (lowest priority)
        pulse_irq(7);
        @(posedge clk); #1;
        check(1'b1, 3'd7, 8'd0, "IRQ 7 lowest priority");
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;

        // Test: Reset during active interrupt
        pulse_irq(3);
        @(posedge clk); #1;
        pulse_ack;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "Reset clears all");
        rst = 0;
        @(posedge clk); #1;

        // Test: Multiple simultaneous IRQs
        irq = 8'b10101010; // IRQ 1, 3, 5, 7
        @(posedge clk); #1;
        irq = 8'd0;
        @(posedge clk); #1;
        check(1'b1, 3'd1, 8'd0, "Simultaneous: IRQ 1 wins");
        pulse_ack;
        @(posedge clk); #1;
        // IRQ 3 should fire next (nested, higher prio than 1? No, 3 > 1 so lower prio)
        // IRQ 3, 5, 7 still pending but lower priority than in-service 1
        check(1'b0, 3'd3, 8'b00000010, "IRQ 3 pending but lower prio than ISR 1");
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b1, 3'd3, 8'd0, "IRQ 3 fires after EOI 1");
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b1, 3'd5, 8'd0, "IRQ 5 fires after EOI 3");
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b1, 3'd7, 8'd0, "IRQ 7 fires after EOI 5");
        pulse_ack;
        @(posedge clk); #1;
        pulse_eoi;
        @(posedge clk); #1;
        check(1'b0, 3'd0, 8'd0, "All IRQs serviced");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
