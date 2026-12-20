`timescale 1ns/1ps

module tb_pwm_counter_8;

    reg clk, rst;
    reg [7:0] duty;
    wire pwm_out;

    pwm_counter_8 uut(.clk(clk), .rst(rst), .duty(duty), .pwm_out(pwm_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    integer high_count;
    integer low_count;
    integer j;

    initial begin
        // Reset
        rst = 1; duty = 8'd0;
        #20;
        rst = 0;

        // After reset, counter=0, duty=0, pwm_out should be 0 (0 < 0 is false)
        #1;
        if (pwm_out === 1'b0) begin
            $display("[PASS] duty=0: pwm_out=%b after reset (expected 0)", pwm_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=0: pwm_out=%b after reset (expected 0)", pwm_out);
            fail_count = fail_count + 1;
        end

        // Test duty=0: run 10 cycles, pwm_out should always be 0
        high_count = 0;
        for (j = 0; j < 10; j = j + 1) begin
            #10;
            if (pwm_out) high_count = high_count + 1;
        end
        if (high_count === 0) begin
            $display("[PASS] duty=0: pwm_out was low for all 10 cycles");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=0: pwm_out was high for %0d/10 cycles, expected 0", high_count);
            fail_count = fail_count + 1;
        end

        // Reset and test duty=128 (50%)
        rst = 1;
        #10;
        rst = 0;
        duty = 8'd128;

        // Run one full PWM period (256 cycles) and count highs
        high_count = 0;
        low_count = 0;
        for (j = 0; j < 256; j = j + 1) begin
            #1; // sample shortly after posedge
            if (pwm_out) high_count = high_count + 1;
            else low_count = low_count + 1;
            #9; // rest of the cycle
        end
        if (high_count === 128) begin
            $display("[PASS] duty=128: high_count=%0d/256 (50%%)", high_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=128: high_count=%0d/256, expected 128", high_count);
            fail_count = fail_count + 1;
        end

        // Reset and test duty=1 (~0.4%)
        rst = 1;
        #10;
        rst = 0;
        duty = 8'd1;

        high_count = 0;
        for (j = 0; j < 256; j = j + 1) begin
            #1;
            if (pwm_out) high_count = high_count + 1;
            #9;
        end
        if (high_count === 1) begin
            $display("[PASS] duty=1: high_count=%0d/256", high_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=1: high_count=%0d/256, expected 1", high_count);
            fail_count = fail_count + 1;
        end

        // Reset and test duty=255 (~99.6%)
        rst = 1;
        #10;
        rst = 0;
        duty = 8'd255;

        high_count = 0;
        for (j = 0; j < 256; j = j + 1) begin
            #1;
            if (pwm_out) high_count = high_count + 1;
            #9;
        end
        if (high_count === 255) begin
            $display("[PASS] duty=255: high_count=%0d/256", high_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=255: high_count=%0d/256, expected 255", high_count);
            fail_count = fail_count + 1;
        end

        // Reset and test duty=64 (25%)
        rst = 1;
        #10;
        rst = 0;
        duty = 8'd64;

        high_count = 0;
        for (j = 0; j < 256; j = j + 1) begin
            #1;
            if (pwm_out) high_count = high_count + 1;
            #9;
        end
        if (high_count === 64) begin
            $display("[PASS] duty=64: high_count=%0d/256 (25%%)", high_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=64: high_count=%0d/256, expected 64", high_count);
            fail_count = fail_count + 1;
        end

        // Test counter starts at 0 after reset: first cycle with duty=64,
        // counter=0, 0 < 64 = true, so pwm_out=1
        rst = 1;
        #10;
        rst = 0;
        duty = 8'd64;
        #1;
        if (pwm_out === 1'b1) begin
            $display("[PASS] First cycle after reset with duty=64: pwm_out=1 (counter=0 < 64)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] First cycle after reset with duty=64: pwm_out=%b, expected 1", pwm_out);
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
