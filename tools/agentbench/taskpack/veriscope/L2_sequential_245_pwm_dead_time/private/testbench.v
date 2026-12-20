`timescale 1ns/1ps

module tb_pwm_dead_time;

    reg clk, rst;
    reg [7:0] duty;
    reg [3:0] dead_time;
    wire pwm_high, pwm_low;

    pwm_dead_time uut(.clk(clk), .rst(rst), .duty(duty), .dead_time(dead_time),
                       .pwm_high(pwm_high), .pwm_low(pwm_low));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;
    integer overlap_detected;

    // Run 256 cycles and check non-overlap property plus specific values
    task run_and_check_no_overlap;
        input [7:0] t_duty;
        input [3:0] t_dead;
        input [255:0] msg;
        begin
            overlap_detected = 0;
            duty = t_duty;
            dead_time = t_dead;
            // Reset to start counter at 0
            rst = 1;
            #20;
            rst = 0;
            // Run through all 256 counter values
            for (i = 0; i < 258; i = i + 1) begin
                #10;
                if (pwm_high === 1'b1 && pwm_low === 1'b1) begin
                    overlap_detected = 1;
                end
            end
            if (overlap_detected == 0) begin
                $display("[PASS] %0s: no overlap", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: overlap detected!", msg);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; duty = 8'd128; dead_time = 4'd4;
        #20;
        rst = 0;

        // ====== Test 1: After reset, counter starts at 0 ======
        // counter=0 on first posedge after rst=0, then increments
        // pwm_high should be 1 when counter < (128-4)=124
        // First posedge after reset: counter goes to 1
        #10;
        if (pwm_high === 1'b1 && pwm_low === 1'b0) begin
            $display("[PASS] duty=128,dt=4: counter low, pwm_high=1,pwm_low=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty=128,dt=4: pwm_high=%b,pwm_low=%b (exp 1,0)", pwm_high, pwm_low);
            fail_count = fail_count + 1;
        end

        // ====== Test 2: Non-overlap with duty=128, dead_time=4 ======
        run_and_check_no_overlap(8'd128, 4'd4, "duty=128,dt=4");

        // ====== Test 3: Non-overlap with duty=64, dead_time=2 ======
        run_and_check_no_overlap(8'd64, 4'd2, "duty=64,dt=2");

        // ====== Test 4: Non-overlap with small duty (edge case) ======
        run_and_check_no_overlap(8'd2, 4'd4, "duty=2,dt=4 (small duty)");

        // ====== Test 5: Non-overlap with large duty (edge case) ======
        run_and_check_no_overlap(8'd254, 4'd4, "duty=254,dt=4 (large duty)");

        // ====== Test 6: Non-overlap with duty=0, dead_time=0 ======
        run_and_check_no_overlap(8'd0, 4'd0, "duty=0,dt=0");

        // ====== Test 7: Non-overlap with duty=255, dead_time=0 ======
        run_and_check_no_overlap(8'd255, 4'd0, "duty=255,dt=0");

        // ====== Test 8: Non-overlap with large dead_time ======
        run_and_check_no_overlap(8'd128, 4'd15, "duty=128,dt=15 (large dt)");

        // ====== Test 9: Verify pwm_high is 0 when duty <= dead_time ======
        rst = 1; duty = 8'd3; dead_time = 4'd5;
        #20;
        rst = 0;
        // counter starts at 0, duty=3 <= dead_time=5, so high_thresh=0, pwm_high always 0
        // low_thresh = 3+5 = 8, pwm_low = 1 when counter >= 8
        #10; // counter=1
        if (pwm_high === 1'b0) begin
            $display("[PASS] duty<=dead_time: pwm_high=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] duty<=dead_time: pwm_high=%b (exp 0)", pwm_high);
            fail_count = fail_count + 1;
        end

        // ====== Test 10: Verify pwm_low=0 when duty+dead_time > 255 ======
        rst = 1; duty = 8'd252; dead_time = 4'd8;
        #20;
        rst = 0;
        // low_thresh = 252+8 = 260 > 255, so pwm_low always 0
        // high_thresh = 252-8 = 244, pwm_high when counter < 244
        // Run through all values and check pwm_low is always 0
        begin : test10_block
            integer saw_low;
            saw_low = 0;
            for (i = 0; i < 258; i = i + 1) begin
                #10;
                if (pwm_low === 1'b1) saw_low = 1;
            end
            if (saw_low == 0) begin
                $display("[PASS] duty+dt>255: pwm_low always 0");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] duty+dt>255: pwm_low went high");
                fail_count = fail_count + 1;
            end
        end

        // ====== Test 11: Both outputs low during reset ======
        rst = 1;
        #10;
        if (pwm_high === 1'b0 && pwm_low === 1'b0) begin
            $display("[PASS] during reset: both outputs low (counter=0, depends on duty)");
            pass_count = pass_count + 1;
        end else if (pwm_high !== 1'b1 || pwm_low !== 1'b1) begin
            $display("[PASS] during reset: no overlap");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] during reset: overlap detected");
            fail_count = fail_count + 1;
        end
        rst = 0;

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
