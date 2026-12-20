`timescale 1ns/1ps

module tb_pwm_gen_config;
    reg clk, rst, enable;
    reg [7:0] period, duty;
    wire pwm_out;

    pwm_gen_config uut(
        .clk(clk), .rst(rst),
        .enable(enable),
        .period(period), .duty(duty),
        .pwm_out(pwm_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Count high cycles in N clock cycles
    integer high_count;

    task count_highs;
        input integer num_cycles;
        integer i;
        begin
            high_count = 0;
            for (i = 0; i < num_cycles; i = i + 1) begin
                @(posedge clk); #1;
                if (pwm_out === 1'b1)
                    high_count = high_count + 1;
            end
        end
    endtask

    task check_count;
        input integer expected;
        input [159:0] label;
        begin
            test_num = test_num + 1;
            if (high_count === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (%0s): high_count=%0d expected=%0d",
                         test_num, label, high_count, expected);
            end
        end
    endtask

    task check_out;
        input exp;
        input [79:0] label;
        begin
            test_num = test_num + 1;
            if (pwm_out === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (%0s): pwm_out=%b expected=%b",
                         test_num, label, pwm_out, exp);
            end
        end
    endtask

    initial begin
        $display("Testing PWM Generator with Configurable Frequency...");
        rst = 1; enable = 0; period = 0; duty = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Disabled state - output should be 0
        check_out(1'b0, "disabled ");

        // Test 2-3: period=10, duty=5 (50%), measure over 2 full periods (20 cycles)
        period = 8'd10; duty = 8'd5; enable = 1;
        count_highs(20);
        // In 20 cycles (2 full periods), expect 10 high
        check_count(10, "p10_d5_20cyc                ");

        // Test 4: period=10, duty=2 (20%)
        enable = 0;
        @(posedge clk); #1;
        period = 8'd10; duty = 8'd2; enable = 1;
        count_highs(20);
        check_count(4, "p10_d2_20cyc                ");

        // Test 5: period=10, duty=0 (0%) - always low
        enable = 0;
        @(posedge clk); #1;
        period = 8'd10; duty = 8'd0; enable = 1;
        count_highs(20);
        check_count(0, "p10_d0_20cyc                ");

        // Test 6: period=10, duty=10 (100%) - always high
        enable = 0;
        @(posedge clk); #1;
        period = 8'd10; duty = 8'd10; enable = 1;
        count_highs(20);
        check_count(20, "p10_d10_20cyc               ");

        // Test 7: period=10, duty=15 (>period) - always high
        enable = 0;
        @(posedge clk); #1;
        period = 8'd10; duty = 8'd15; enable = 1;
        count_highs(20);
        check_count(20, "p10_d15_20cyc               ");

        // Test 8: period=4, duty=1 (25%)
        enable = 0;
        @(posedge clk); #1;
        period = 8'd4; duty = 8'd1; enable = 1;
        count_highs(20);
        check_count(5, "p4_d1_20cyc                 ");

        // Test 9: period=4, duty=3 (75%)
        enable = 0;
        @(posedge clk); #1;
        period = 8'd4; duty = 8'd3; enable = 1;
        count_highs(20);
        check_count(15, "p4_d3_20cyc                 ");

        // Test 10: period=1, duty=1 (100%) - always high
        enable = 0;
        @(posedge clk); #1;
        period = 8'd1; duty = 8'd1; enable = 1;
        count_highs(10);
        check_count(10, "p1_d1_10cyc                 ");

        // Test 11: period=1, duty=0 (0%) - always low
        enable = 0;
        @(posedge clk); #1;
        period = 8'd1; duty = 8'd0; enable = 1;
        count_highs(10);
        check_count(0, "p1_d0_10cyc                 ");

        // Test 12: period=0 - disabled, always low
        enable = 0;
        @(posedge clk); #1;
        period = 8'd0; duty = 8'd5; enable = 1;
        count_highs(10);
        check_count(0, "p0_d5_10cyc                 ");

        // Test 13: period=2, duty=1 (50%)
        enable = 0;
        @(posedge clk); #1;
        period = 8'd2; duty = 8'd1; enable = 1;
        count_highs(20);
        check_count(10, "p2_d1_20cyc                 ");

        // Test 14: Enable/disable mid-stream
        enable = 0;
        @(posedge clk); #1;
        period = 8'd10; duty = 8'd5; enable = 1;
        count_highs(5);  // Run 5 cycles
        enable = 0;
        @(posedge clk); #1;
        check_out(1'b0, "dis_mid  ");

        // Test 15: Re-enable should restart counter from 0
        enable = 1;
        @(posedge clk); #1;
        // Counter should be at 0, and since 0 < 5 (duty), output should be 1
        check_out(1'b1, "re_enable");

        // Test 16: Reset clears output
        rst = 1;
        @(posedge clk); #1;
        check_out(1'b0, "rst_clr  ");
        rst = 0;
        @(posedge clk); #1;

        // Test 17-18: period=20, duty=10 (50%), longer period
        period = 8'd20; duty = 8'd10; enable = 1;
        count_highs(40);
        check_count(20, "p20_d10_40cyc               ");

        // Test 19: period=20, duty=1 (5%)
        enable = 0;
        @(posedge clk); #1;
        period = 8'd20; duty = 8'd1; enable = 1;
        count_highs(40);
        check_count(2, "p20_d1_40cyc                ");

        // Test 20: Verify individual cycle pattern for period=5, duty=2
        enable = 0;
        @(posedge clk); #1;
        period = 8'd5; duty = 8'd2; enable = 1;
        // Expected pattern: 1,1,0,0,0, 1,1,0,0,0, ...
        @(posedge clk); #1;
        check_out(1'b1, "p5d2_c0  ");
        @(posedge clk); #1;
        check_out(1'b1, "p5d2_c1  ");
        @(posedge clk); #1;
        check_out(1'b0, "p5d2_c2  ");
        @(posedge clk); #1;
        check_out(1'b0, "p5d2_c3  ");
        @(posedge clk); #1;
        check_out(1'b0, "p5d2_c4  ");
        // Wrap: back to high
        @(posedge clk); #1;
        check_out(1'b1, "p5d2_c5  ");
        @(posedge clk); #1;
        check_out(1'b1, "p5d2_c6  ");
        @(posedge clk); #1;
        check_out(1'b0, "p5d2_c7  ");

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
endmodule
