`timescale 1ns/1ps

module tb_motor_pwm_ctrl;

    reg clk, rst;
    reg [7:0] target_speed;
    reg [3:0] ramp_rate;
    reg enable;
    wire pwm_out;
    wire [7:0] current_speed;

    motor_pwm_ctrl uut (
        .clk(clk), .rst(rst),
        .target_speed(target_speed),
        .ramp_rate(ramp_rate),
        .enable(enable),
        .pwm_out(pwm_out),
        .current_speed(current_speed)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;
    integer ones;

    task check_speed;
        input [7:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (current_speed !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - speed=%0d exp=%0d", test_num, desc, current_speed, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_pwm;
        input exp_pwm;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (pwm_out !== exp_pwm) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pwm=%b exp=%b", test_num, desc, pwm_out, exp_pwm);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    // Wait for N PWM periods (N * 256 clocks)
    task wait_pwm_periods;
        input integer n;
        integer j;
        begin
            for (j = 0; j < n * 256; j = j + 1) begin
                @(posedge clk); #1;
            end
        end
    endtask

    initial begin
        $display("Testing DC Motor PWM Controller...");

        rst = 1; target_speed = 8'd0; ramp_rate = 4'd1; enable = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Initial state
        check_speed(8'd0, "Init speed 0");
        check_pwm(1'b0, "Init pwm low");

        // Test 2: Enable with target=100, ramp_rate=10
        enable = 1;
        target_speed = 8'd100;
        ramp_rate = 4'd10;

        // After 1 PWM period (256 clocks), speed should ramp by 10
        wait_pwm_periods(1);
        check_speed(8'd10, "After 1 period: speed=10");

        // After another period
        wait_pwm_periods(1);
        check_speed(8'd20, "After 2 periods: speed=20");

        // After 8 more periods (total 10), speed should be 100
        wait_pwm_periods(8);
        check_speed(8'd100, "After 10 periods: speed=100");

        // Test 3: Speed stays at target
        wait_pwm_periods(1);
        check_speed(8'd100, "Speed stays at 100");

        // Test 4: Change target down to 50
        target_speed = 8'd50;
        wait_pwm_periods(1);
        check_speed(8'd90, "Ramp down: 100->90");
        wait_pwm_periods(4);
        check_speed(8'd50, "Ramp down to 50");

        // Test 5: PWM duty cycle check
        // current_speed = 50, measure PWM over one period
        ones = 0;
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk); #1;
            if (pwm_out) ones = ones + 1;
        end
        test_num = test_num + 1;
        if (ones !== 50) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: PWM duty - ones=%0d exp=50", test_num, ones);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 6: ramp_rate=0 means no change
        ramp_rate = 4'd0;
        target_speed = 8'd200;
        wait_pwm_periods(3);
        check_speed(8'd50, "ramp_rate=0: speed holds");

        // Test 7: Ramp doesn't overshoot target
        ramp_rate = 4'd15;
        target_speed = 8'd60;
        // current_speed=50, need to go to 60. ramp_rate=15 would overshoot
        wait_pwm_periods(1);
        check_speed(8'd60, "No overshoot: 50->60 with rate 15");

        // Test 8: Disable forces pwm_out=0 and ramps down
        enable = 0;
        ramp_rate = 4'd10;
        @(posedge clk); #1;
        check_pwm(1'b0, "Disable: pwm forced low");
        wait_pwm_periods(1);
        check_speed(8'd50, "Disable: ramp down 60->50");
        wait_pwm_periods(5);
        check_speed(8'd0, "Disable: ramped to 0");

        // Test 9: Re-enable
        enable = 1;
        target_speed = 8'd30;
        ramp_rate = 4'd15;
        wait_pwm_periods(1);
        check_speed(8'd15, "Re-enable: 0->15");
        wait_pwm_periods(1);
        check_speed(8'd30, "Re-enable: 15->30");

        // Test 10: Reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check_speed(8'd0, "Reset speed 0");
        check_pwm(1'b0, "Reset pwm 0");

        // Test 11: Large ramp to max speed
        enable = 1;
        target_speed = 8'd255;
        ramp_rate = 4'd15;
        // 255/15 = 17 periods to reach
        wait_pwm_periods(17);
        check_speed(8'd255, "Ramp to 255");

        // Verify PWM with speed=255: should be high for 255 out of 256 cycles
        ones = 0;
        for (i = 0; i < 256; i = i + 1) begin
            @(posedge clk); #1;
            if (pwm_out) ones = ones + 1;
        end
        test_num = test_num + 1;
        if (ones !== 255) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: PWM@255 duty - ones=%0d exp=255", test_num, ones);
        end else begin
            pass_count = pass_count + 1;
        end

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
        #5000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
