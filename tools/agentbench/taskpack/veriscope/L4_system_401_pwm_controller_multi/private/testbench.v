`timescale 1ns/1ps

module tb_pwm_ctrl_8ch;

    reg clk;
    reg rst;
    reg [3:0] addr;
    reg [15:0] wdata;
    reg we;
    wire [7:0] pwm_out;

    pwm_ctrl_8ch uut (
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .wdata(wdata),
        .we(we),
        .pwm_out(pwm_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    task write_reg;
        input [3:0] a;
        input [15:0] d;
        begin
            addr = a;
            wdata = d;
            we = 1'b1;
            @(posedge clk);
            #1;
            we = 1'b0;
        end
    endtask

    task wait_cycles;
        input integer n;
        integer c;
        begin
            for (c = 0; c < n; c = c + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin
        $display("Testing 8-Channel PWM Controller...");

        // Initialize
        rst = 1; addr = 0; wdata = 0; we = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({56'd0, pwm_out}, {56'd0, 8'd0}, "Reset: pwm_out=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: All channels disabled (period=0) ===
        wait_cycles(10);
        check({56'd0, pwm_out}, {56'd0, 8'd0}, "Disabled: pwm_out=0");

        // === Test 2: Configure channel 0: period=10, duty=5 (50%) ===
        write_reg(4'd8, 16'd10);  // period[0] = 10
        write_reg(4'd0, 16'd5);   // duty[0] = 5

        // Wait and sample pwm_out[0] over a full period
        // Let counters stabilize
        wait_cycles(2);

        // Now sample for 10 cycles. Counter goes 0..9 (wraps at 10->0)
        // pwm_out[0] should be 1 when counter < 5, 0 when counter >= 5
        begin : ch0_test
            integer high_count;
            high_count = 0;
            for (i = 0; i < 10; i = i + 1) begin
                if (pwm_out[0] == 1'b1) begin
                    high_count = high_count + 1;
                end
                @(posedge clk);
                #1;
            end
            // Should see 5 high cycles in 10 (approximately, depends on phase)
            // But the exact pattern depends on when we start. Let's check over 20 cycles.
        end

        // More reliable: check over 2 full periods (20 cycles)
        begin : ch0_test2
            integer high2;
            high2 = 0;
            for (i = 0; i < 20; i = i + 1) begin
                if (pwm_out[0] == 1'b1) begin
                    high2 = high2 + 1;
                end
                @(posedge clk);
                #1;
            end
            check({48'd0, high2[15:0]}, {48'd0, 16'd10}, "Ch0 50%: 10 high in 20 cycles");
        end

        // === Test 3: Channel 1: period=4, duty=1 (25%) ===
        write_reg(4'd9, 16'd4);   // period[1] = 4
        write_reg(4'd1, 16'd1);   // duty[1] = 1

        wait_cycles(2);
        begin : ch1_test
            integer high1;
            high1 = 0;
            for (i = 0; i < 20; i = i + 1) begin
                if (pwm_out[1] == 1'b1) begin
                    high1 = high1 + 1;
                end
                @(posedge clk);
                #1;
            end
            check({48'd0, high1[15:0]}, {48'd0, 16'd5}, "Ch1 25%: 5 high in 20 cycles");
        end

        // === Test 4: Channel 2: period=8, duty=8 (100% - duty >= period) ===
        write_reg(4'd10, 16'd8);  // period[2] = 8
        write_reg(4'd2, 16'd8);   // duty[2] = 8

        wait_cycles(2);
        begin : ch2_test
            integer high2;
            high2 = 0;
            for (i = 0; i < 16; i = i + 1) begin
                if (pwm_out[2] == 1'b1) begin
                    high2 = high2 + 1;
                end
                @(posedge clk);
                #1;
            end
            check({48'd0, high2[15:0]}, {48'd0, 16'd16}, "Ch2 100%: all high");
        end

        // === Test 5: Channel 3: period=8, duty=0 (0%) ===
        write_reg(4'd11, 16'd8);  // period[3] = 8
        write_reg(4'd3, 16'd0);   // duty[3] = 0

        wait_cycles(2);
        begin : ch3_test
            integer high3;
            high3 = 0;
            for (i = 0; i < 16; i = i + 1) begin
                if (pwm_out[3] == 1'b1) begin
                    high3 = high3 + 1;
                end
                @(posedge clk);
                #1;
            end
            check({48'd0, high3[15:0]}, {48'd0, 16'd0}, "Ch3 0%: all low");
        end

        // === Test 6: Multiple channels simultaneously ===
        // Ch4: period=6, duty=3 (50%)
        // Ch5: period=5, duty=2 (40%)
        write_reg(4'd12, 16'd6);  // period[4] = 6
        write_reg(4'd4, 16'd3);   // duty[4] = 3
        write_reg(4'd13, 16'd5);  // period[5] = 5
        write_reg(4'd5, 16'd2);   // duty[5] = 2

        wait_cycles(2);
        begin : multi_test
            integer h4, h5;
            h4 = 0; h5 = 0;
            for (i = 0; i < 30; i = i + 1) begin
                if (pwm_out[4] == 1'b1) h4 = h4 + 1;
                if (pwm_out[5] == 1'b1) h5 = h5 + 1;
                @(posedge clk);
                #1;
            end
            check({48'd0, h4[15:0]}, {48'd0, 16'd15}, "Ch4 50%: 15 high in 30");
            check({48'd0, h5[15:0]}, {48'd0, 16'd12}, "Ch5 40%: 12 high in 30");
        end

        // === Test 7: Dynamic duty update ===
        // Change ch0 duty from 5 to 8 (period still 10 -> 80%)
        write_reg(4'd0, 16'd8);   // duty[0] = 8

        // Wait for alignment then count
        // Let counter finish current period
        wait_cycles(12);

        begin : dyn_test
            integer hd;
            hd = 0;
            for (i = 0; i < 20; i = i + 1) begin
                if (pwm_out[0] == 1'b1) hd = hd + 1;
                @(posedge clk);
                #1;
            end
            // Expect about 16 high out of 20 (80%)
            check({48'd0, hd[15:0]}, {48'd0, 16'd16}, "Ch0 80%: 16 high in 20");
        end

        // === Test 8: Disable channel by setting period=0 ===
        write_reg(4'd8, 16'd0);   // period[0] = 0

        wait_cycles(5);
        check({63'd0, pwm_out[0]}, {63'd0, 1'b0}, "Ch0 disabled: output=0");

        wait_cycles(5);
        check({63'd0, pwm_out[0]}, {63'd0, 1'b0}, "Ch0 disabled: stays 0");

        // === Test 9: Re-enable channel ===
        write_reg(4'd8, 16'd4);   // period[0] = 4
        write_reg(4'd0, 16'd2);   // duty[0] = 2

        wait_cycles(2);
        begin : reen_test
            integer hr;
            hr = 0;
            for (i = 0; i < 16; i = i + 1) begin
                if (pwm_out[0] == 1'b1) hr = hr + 1;
                @(posedge clk);
                #1;
            end
            check({48'd0, hr[15:0]}, {48'd0, 16'd8}, "Ch0 re-enabled 50%: 8 high in 16");
        end

        // === Test 10: Reset clears all ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        check({56'd0, pwm_out}, {56'd0, 8'd0}, "Full reset: pwm_out=0");
        rst = 0;
        @(posedge clk);
        #1;

        // All should be disabled after reset
        wait_cycles(10);
        check({56'd0, pwm_out}, {56'd0, 8'd0}, "Post-reset: all disabled");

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
        #1000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
