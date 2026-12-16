`timescale 1ns/1ps

module tb_timer_sys_4ch;

    reg clk, rst;
    reg [3:0] addr;
    reg [15:0] wdata;
    reg we;
    wire [15:0] rdata;
    reg [3:0] capture_in;
    wire [3:0] pwm_out;
    wire [3:0] irq;

    timer_sys_4ch uut (
        .clk(clk), .rst(rst),
        .addr(addr), .wdata(wdata), .we(we), .rdata(rdata),
        .capture_in(capture_in), .pwm_out(pwm_out), .irq(irq)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Helper task to write a register
    task write_reg;
        input [1:0] ch;
        input [1:0] reg_idx;
        input [15:0] data;
        begin
            addr = {ch, reg_idx};
            wdata = data;
            we = 1;
            @(posedge clk); #1;
            we = 0;
        end
    endtask

    // Helper task to read and check
    task read_check;
        input [1:0] ch;
        input [1:0] reg_idx;
        input [15:0] expected;
        input [255:0] desc;
        begin
            addr = {ch, reg_idx};
            we = 0;
            #1;
            test_num = test_num + 1;
            if (rdata !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h exp %h", test_num, desc, rdata, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_irq;
        input [3:0] exp_irq;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (irq !== exp_irq) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - irq=%b exp %b", test_num, desc, irq, exp_irq);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_pwm;
        input [3:0] exp_pwm;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (pwm_out !== exp_pwm) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pwm=%b exp %b", test_num, desc, pwm_out, exp_pwm);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    integer cyc;

    initial begin
        $display("Testing Timer/Counter System 4ch...");

        rst = 1; addr = 0; wdata = 0; we = 0; capture_in = 4'b0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Read initial state - all zeros
        read_check(2'd0, 2'b00, 16'h0000, "Ch0 CTRL init");
        read_check(2'd0, 2'b01, 16'h0000, "Ch0 COUNT init");

        // Test 3: Setup channel 0: count up, reload=5, auto-reload, enable
        write_reg(2'd0, 2'b10, 16'd5);   // RELOAD = 5
        write_reg(2'd0, 2'b00, 16'h0005); // EN=1, DIR=0, AUTO_RELOAD=1
        // ctrl = 0b00101 = 0x05

        // Count should increment each cycle: 0,1,2,3,4,5(irq+reload to 0),1,2,...
        // Wait for count to reach reload
        @(posedge clk); #1; // count: 0->1
        @(posedge clk); #1; // count: 1->2
        @(posedge clk); #1; // count: 2->3
        @(posedge clk); #1; // count: 3->4
        @(posedge clk); #1; // count: 4->5 -> IRQ fires, reloads to 0
        check_irq(4'b0001, "Ch0 IRQ at reload");

        // After IRQ, count should have reloaded to 0
        read_check(2'd0, 2'b01, 16'd0, "Ch0 count reloaded to 0");

        // Next cycle IRQ should be gone
        @(posedge clk); #1;
        check_irq(4'b0000, "Ch0 IRQ cleared");

        // Test: Disable timer
        write_reg(2'd0, 2'b00, 16'h0000); // Disable
        read_check(2'd0, 2'b01, 16'd1, "Ch0 count=1 before disable");
        @(posedge clk); #1;
        @(posedge clk); #1;
        // Count should not change while disabled
        read_check(2'd0, 2'b01, 16'd1, "Ch0 count held at 1 while disabled");

        // Test: Count down mode on channel 1
        write_reg(2'd1, 2'b10, 16'd4);    // RELOAD = 4
        write_reg(2'd1, 2'b01, 16'd4);    // COUNT = 4
        write_reg(2'd1, 2'b00, 16'h0007); // EN=1, DIR=1, AUTO_RELOAD=1
        // Count down: 4,3,2,1,0(irq+reload to 4),...
        @(posedge clk); #1; // 4->3
        @(posedge clk); #1; // 3->2
        @(posedge clk); #1; // 2->1
        @(posedge clk); #1; // 1->0 -> IRQ
        check_irq(4'b0010, "Ch1 IRQ countdown");
        read_check(2'd1, 2'b01, 16'd4, "Ch1 reloaded to 4");

        // Disable channel 1
        write_reg(2'd1, 2'b00, 16'h0000);

        // Test: One-shot mode (no auto-reload), count up on channel 2
        write_reg(2'd2, 2'b10, 16'd3);    // RELOAD = 3
        write_reg(2'd2, 2'b01, 16'd0);    // COUNT = 0
        write_reg(2'd2, 2'b00, 16'h0001); // EN=1, DIR=0, AUTO_RELOAD=0
        @(posedge clk); #1; // 0->1
        @(posedge clk); #1; // 1->2
        @(posedge clk); #1; // 2->3 -> IRQ, EN cleared
        check_irq(4'b0100, "Ch2 one-shot IRQ");
        // EN should be cleared
        read_check(2'd2, 2'b00, 16'h0000, "Ch2 EN cleared after one-shot");
        @(posedge clk); #1;
        // Count should not change
        read_check(2'd2, 2'b01, 16'd3, "Ch2 count held after stop");

        // Test: PWM mode on channel 0
        // Reload=10, PWM threshold = 10/2 = 5
        // PWM high when count < 5, low when count >= 5
        write_reg(2'd0, 2'b10, 16'd10);   // RELOAD = 10
        write_reg(2'd0, 2'b01, 16'd0);    // COUNT = 0
        write_reg(2'd0, 2'b00, 16'h000D); // EN=1, DIR=0, AUTO_RELOAD=1, PWM_EN=1
        // ctrl = 0b01101 = 0x0D

        @(posedge clk); #1; // count=0->1, count was 0 < 5, pwm should be high
        check_pwm(4'b0001, "Ch0 PWM high at count 0");

        @(posedge clk); #1; // count=1->2
        @(posedge clk); #1; // count=2->3
        @(posedge clk); #1; // count=3->4
        @(posedge clk); #1; // count=4->5, count was 4 < 5, still high
        check_pwm(4'b0001, "Ch0 PWM high at count 4");

        @(posedge clk); #1; // count=5->6, count was 5 >= 5, pwm low
        check_pwm(4'b0000, "Ch0 PWM low at count 5");

        // Disable
        write_reg(2'd0, 2'b00, 16'h0000);

        // Test: Capture mode on channel 3
        write_reg(2'd3, 2'b10, 16'd100);  // RELOAD = 100
        write_reg(2'd3, 2'b01, 16'd0);    // COUNT = 0
        write_reg(2'd3, 2'b00, 16'h0015); // EN=1, DIR=0, AUTO_RELOAD=1, CAP_EN=1
        // ctrl = 0b10101 = 0x15

        // Let counter run for a few cycles
        @(posedge clk); #1; // count=1
        @(posedge clk); #1; // count=2
        @(posedge clk); #1; // count=3

        // Trigger capture on channel 3 (rising edge)
        capture_in = 4'b1000;
        @(posedge clk); #1; // count=4, capture latches 3 (prev cycle)
        // Actually, capture happens when the rising edge is detected
        // The capture register should latch the count value at the clock edge
        // where capture_in transitions from 0 to 1
        // At this posedge: cap_prev[3] was 0, capture_in[3] is 1, so capture fires
        // count[3] at this moment (before increment) - actually count was already updated
        // The capture latches count[i] which has just been incremented in the same cycle
        // Let's check what was captured
        read_check(2'd3, 2'b11, 16'd3, "Ch3 capture value");
        // Note: count was 3 at the time capture_in rose, then count becomes 4
        // But in the sequential block, capture happens in the same always block after counter update
        // Actually our reference code: count increments first (count becomes 4), then capture
        // latches the already-incremented count. Let me re-examine...
        // In the reference, within the same always block:
        //   1. count increments (3->4)
        //   2. capture check happens (sees capture_in rising, latches count = 4)
        // But due to non-blocking assignments, count is still 3 when capture reads it!
        // Non-blocking: count[i] <= count[i] + 1 schedules the new value but doesn't
        // take effect until end of time step. So capture[i] <= count[i] reads the old value (3).
        // That's correct - we expect 3.

        capture_in = 4'b0000; // Clear capture
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Trigger another capture at count=7
        capture_in = 4'b1000;
        @(posedge clk); #1;
        // count was 7 when capture_in rose (after 4 more cycles from count=3: 4,5,6,7)
        // Actually: after first capture at count=3, then clear capture_in, count continues:
        // Next cycles: 4, 5, 6, then capture_in goes high at next posedge
        // So count should be 6 at the capture point
        read_check(2'd3, 2'b11, 16'd6, "Ch3 capture value 2");
        capture_in = 4'b0000;

        // Disable all
        write_reg(2'd3, 2'b00, 16'h0000);

        // Test: Reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        read_check(2'd0, 2'b00, 16'h0000, "Reset ch0 ctrl");
        read_check(2'd0, 2'b01, 16'h0000, "Reset ch0 count");
        check_irq(4'b0000, "Reset IRQ");
        check_pwm(4'b0000, "Reset PWM");

        @(posedge clk); #1;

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
