`timescale 1ns/1ps

module tb_cordic_atan;

    reg clk;
    reg rst;
    reg start;
    reg signed [15:0] x_in;
    reg signed [15:0] y_in;
    wire signed [15:0] angle_out;
    wire done;

    cordic_atan uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .x_in(x_in),
        .y_in(y_in),
        .angle_out(angle_out),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer wait_count;

    // Tolerance for CORDIC approximation (allow +/- tolerance)
    task check_angle;
        input signed [15:0] exp_angle;
        input signed [15:0] tolerance;
        input [255:0] test_desc;
        reg signed [15:0] diff;
        begin
            test_num = test_num + 1;
            diff = angle_out - exp_angle;
            if (diff < 0) diff = -diff;
            if (diff <= tolerance) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - angle_out=%0d (exp ~%0d, tol=%0d, diff=%0d)",
                         test_num, test_desc, angle_out, exp_angle, tolerance, diff);
            end
        end
    endtask

    task run_cordic;
        input signed [15:0] x_val;
        input signed [15:0] y_val;
        begin
            @(posedge clk);
            #1;
            x_in = x_val;
            y_in = y_val;
            start = 1;
            @(posedge clk);
            #1;
            start = 0;
            // Wait for done
            wait_count = 0;
            while (!done && wait_count < 20) begin
                @(posedge clk);
                #1;
                wait_count = wait_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing CORDIC Arctangent Calculator...");

        // Initialize
        rst = 1; start = 0; x_in = 0; y_in = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // Test 1: atan2(0, 1000) = 0 degrees = 0
        run_cordic(16'sd1000, 16'sd0);
        check_angle(16'sd0, 16'sd200, "atan2(0,1000) ~ 0 deg");

        // Test 2: atan2(1000, 1000) = 45 degrees = 8192
        run_cordic(16'sd1000, 16'sd1000);
        check_angle(16'sd8192, 16'sd400, "atan2(1000,1000) ~ 45 deg");

        // Test 3: atan2(577, 1000) ~ 30 degrees = 5461
        run_cordic(16'sd1000, 16'sd577);
        check_angle(16'sd5461, 16'sd500, "atan2(577,1000) ~ 30 deg");

        // Test 4: atan2(1000, 577) ~ 60 degrees = 10923
        run_cordic(16'sd577, 16'sd1000);
        check_angle(16'sd10923, 16'sd500, "atan2(1000,577) ~ 60 deg");

        // Test 5: atan2(1000, 0) ~ 90 degrees = 16384
        // x=small positive, y=large for near-90
        run_cordic(16'sd1, 16'sd1000);
        check_angle(16'sd16384, 16'sd600, "atan2(1000,1) ~ 90 deg");

        // Test 6: atan2(414, 1000) ~ 22.5 degrees = 4096
        run_cordic(16'sd1000, 16'sd414);
        check_angle(16'sd4096, 16'sd500, "atan2(414,1000) ~ 22.5 deg");

        // Test 7: atan2(100, 1000) ~ 5.7 degrees = 1039
        run_cordic(16'sd1000, 16'sd100);
        check_angle(16'sd1039, 16'sd400, "atan2(100,1000) ~ 5.7 deg");

        // Test 8: atan2(500, 500) = 45 degrees = 8192
        run_cordic(16'sd500, 16'sd500);
        check_angle(16'sd8192, 16'sd400, "atan2(500,500) ~ 45 deg");

        // Test 9: atan2(2000, 2000) = 45 degrees = 8192
        run_cordic(16'sd2000, 16'sd2000);
        check_angle(16'sd8192, 16'sd400, "atan2(2000,2000) ~ 45 deg");

        // Test 10: atan2(176, 1000) ~ 10 degrees = 1820
        run_cordic(16'sd1000, 16'sd176);
        check_angle(16'sd1820, 16'sd500, "atan2(176,1000) ~ 10 deg");

        // Test 11: atan2(1, 1) = 45 degrees = 8192
        run_cordic(16'sd1, 16'sd1);
        check_angle(16'sd8192, 16'sd400, "atan2(1,1) ~ 45 deg");

        // Test 12: atan2(3000, 1000) ~ 71.6 degrees = 13050
        run_cordic(16'sd1000, 16'sd3000);
        check_angle(16'sd13050, 16'sd600, "atan2(3000,1000) ~ 71.6 deg");

        // Test 13: Reset during computation
        @(posedge clk);
        #1;
        x_in = 16'sd1000;
        y_in = 16'sd1000;
        start = 1;
        @(posedge clk);
        #1;
        start = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset should clear done", test_num);
        end

        // Test 14: Computation after reset
        run_cordic(16'sd1000, 16'sd1000);
        check_angle(16'sd8192, 16'sd400, "Post-reset: atan2(1000,1000) ~ 45 deg");

        // Test 15: done deasserts after one cycle
        @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after one cycle", test_num);
        end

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
