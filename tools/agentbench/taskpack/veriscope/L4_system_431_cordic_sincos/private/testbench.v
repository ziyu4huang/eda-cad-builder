`timescale 1ns/1ps

module tb_cordic_sincos;

    reg clk, rst;
    reg start;
    reg [15:0] angle;
    wire signed [15:0] sin_out;
    wire signed [15:0] cos_out;
    wire done;

    cordic_sincos uut (
        .clk(clk), .rst(rst),
        .start(start), .angle(angle),
        .sin_out(sin_out), .cos_out(cos_out),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task wait_done;
        integer timeout;
        begin
            timeout = 0;
            while (done !== 1'b1 && timeout < 100) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            if (timeout >= 100) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: done timeout for angle=%0d", test_num, angle);
            end
        end
    endtask

    task run_and_check;
        input [15:0] ang;
        input signed [15:0] exp_sin;
        input signed [15:0] exp_cos;
        input integer tol;
        input [255:0] desc;
        integer sin_diff, cos_diff;
        begin
            angle = ang;
            start = 1;
            @(posedge clk); #1;
            start = 0;
            wait_done;

            test_num = test_num + 1;
            sin_diff = sin_out - exp_sin;
            if (sin_diff < 0) sin_diff = -sin_diff;
            cos_diff = cos_out - exp_cos;
            if (cos_diff < 0) cos_diff = -cos_diff;

            if (sin_diff > tol || cos_diff > tol) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - sin=%0d(exp %0d diff %0d) cos=%0d(exp %0d diff %0d)",
                         test_num, desc, sin_out, exp_sin, sin_diff, cos_out, exp_cos, cos_diff);
            end else begin
                pass_count = pass_count + 1;
            end
            @(posedge clk); #1;
        end
    endtask

    // Tolerance: 800 (~2.4% of 32768)
    integer tol;

    initial begin
        $display("Testing CORDIC Sine/Cosine...");
        tol = 800;

        rst = 1; start = 0; angle = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (sin_out !== 16'sd0 || cos_out !== 16'sd0 || done !== 1'b0) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 2: 0 degrees (angle=0) -> sin=0, cos=32768
        run_and_check(16'd0, 16'sd0, 16'sd32767, tol, "0 deg");

        // Test 3: 45 degrees (angle=8192) -> sin=23170, cos=23170
        run_and_check(16'd8192, 16'sd23170, 16'sd23170, tol, "45 deg");

        // Test 4: 90 degrees (angle=16384) -> sin=32768, cos=0
        // Note: 32768 overflows signed 16-bit, so expect 32767 or -32768
        // In Q15, sin(90)=1.0 = 32768 which is exactly -32768 in signed 16-bit
        // So we should expect sin ~ 32767 (just under full scale) and cos ~ 0
        run_and_check(16'd16384, 16'sd32767, 16'sd0, tol, "90 deg");

        // Test 5: 30 degrees (angle=5461) -> sin=16384, cos=28378
        run_and_check(16'd5461, 16'sd16384, 16'sd28378, tol, "30 deg");

        // Test 6: 60 degrees (angle=10923) -> sin=28378, cos=16384
        run_and_check(16'd10923, 16'sd28378, 16'sd16384, tol, "60 deg");

        // Test 7: 180 degrees (angle=32768) -> sin=0, cos=-32768
        run_and_check(16'd32768, 16'sd0, -16'sd32767, tol, "180 deg");

        // Test 8: 270 degrees (angle=49152) -> sin=-32768, cos=0
        run_and_check(16'd49152, -16'sd32767, 16'sd0, tol, "270 deg");

        // Test 9: 135 degrees (angle=24576) -> sin=23170, cos=-23170
        run_and_check(16'd24576, 16'sd23170, -16'sd23170, tol, "135 deg");

        // Test 10: 225 degrees (angle=40960) -> sin=-23170, cos=-23170
        run_and_check(16'd40960, -16'sd23170, -16'sd23170, tol, "225 deg");

        // Test 11: 315 degrees (angle=57344) -> sin=-23170, cos=23170
        run_and_check(16'd57344, -16'sd23170, 16'sd23170, tol, "315 deg");

        // Test 12: Small angle ~1 degree (angle=182) -> sin~572, cos~32762
        run_and_check(16'd182, 16'sd572, 16'sd32762, tol, "~1 deg");

        // Test 13: Done pulse should be exactly 1 cycle
        angle = 16'd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        // done is high now
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (done !== 1'b0) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done not deasserted after 1 cycle", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 14: Back-to-back operations
        angle = 16'd8192; // 45 deg
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        // Immediately start another
        angle = 16'd16384; // 90 deg
        start = 1;
        @(posedge clk); #1;
        start = 0;
        wait_done;
        test_num = test_num + 1;
        // Just check it completed without timeout
        pass_count = pass_count + 1;

        // Test 15: Reset during computation
        angle = 16'd8192;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (done !== 1'b0 && sin_out !== 16'sd0 && cos_out !== 16'sd0) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset during computation", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Verify module still works after reset
        run_and_check(16'd8192, 16'sd23170, 16'sd23170, tol, "45 deg after reset");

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
