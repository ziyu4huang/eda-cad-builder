`timescale 1ns/1ps

module tb_i2c_start_stop;
    reg clk, rst;
    reg generate_start, generate_stop;
    wire scl, sda, busy;

    i2c_start_stop uut(
        .clk(clk), .rst(rst),
        .generate_start(generate_start),
        .generate_stop(generate_stop),
        .scl(scl), .sda(sda), .busy(busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input exp_scl, exp_sda, exp_busy;
        input [79:0] label;
        begin
            test_num = test_num + 1;
            if (scl === exp_scl && sda === exp_sda && busy === exp_busy) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (%0s): scl=%b(exp %b) sda=%b(exp %b) busy=%b(exp %b) t=%0t",
                         test_num, label, scl, exp_scl, sda, exp_sda, busy, exp_busy, $time);
            end
        end
    endtask

    initial begin
        $display("Testing I2C Start/Stop Condition Generator...");
        rst = 1; generate_start = 0; generate_stop = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Check idle state: SCL=1, SDA=1, busy=0
        check(1'b1, 1'b1, 1'b0, "idle     ");

        // === Generate START condition ===
        generate_start = 1;
        @(posedge clk); #1;
        generate_start = 0;

        // After trigger: SCL=1, SDA=1, busy=1 (START_S1 state)
        check(1'b1, 1'b1, 1'b1, "start_s1 ");

        @(posedge clk); #1;
        // START_S2: SCL=1, SDA=0 (the actual start condition)
        check(1'b1, 1'b0, 1'b1, "start_s2 ");

        @(posedge clk); #1;
        // START_S3: SCL=0, SDA=0
        check(1'b0, 1'b0, 1'b1, "start_s3 ");

        @(posedge clk); #1;
        // Back to IDLE: SCL=0, SDA=0, busy=0
        check(1'b0, 1'b0, 1'b0, "start_don");

        // Wait a couple cycles
        repeat(2) @(posedge clk);
        #1;

        // === Generate STOP condition ===
        generate_stop = 1;
        @(posedge clk); #1;
        generate_stop = 0;

        // After trigger: SCL=0, SDA=0, busy=1 (STOP_S1 state)
        check(1'b0, 1'b0, 1'b1, "stop_s1  ");

        @(posedge clk); #1;
        // STOP_S2: SCL=1, SDA=0
        check(1'b1, 1'b0, 1'b1, "stop_s2  ");

        @(posedge clk); #1;
        // STOP_S3: SCL=1, SDA=1 (the actual stop condition)
        check(1'b1, 1'b1, 1'b1, "stop_s3  ");

        @(posedge clk); #1;
        // Back to IDLE: SCL=1, SDA=1, busy=0
        check(1'b1, 1'b1, 1'b0, "stop_done");

        // Wait
        repeat(2) @(posedge clk);
        #1;

        // === Test: commands ignored while busy ===
        generate_start = 1;
        @(posedge clk); #1;
        generate_start = 0;
        // Now busy. Try to issue stop during start generation
        generate_stop = 1;
        @(posedge clk); #1;
        generate_stop = 0;
        // Should still be in start sequence (START_S2)
        check(1'b1, 1'b0, 1'b1, "ign_stop ");

        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b1, "ign_s3   ");

        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b0, "ign_done ");

        // === Start then Stop sequence ===
        generate_start = 1;
        @(posedge clk); #1;
        generate_start = 0;
        // Wait for start to complete
        repeat(3) @(posedge clk);
        #1;
        check(1'b0, 1'b0, 1'b0, "s2_idle  ");

        // Now issue stop
        generate_stop = 1;
        @(posedge clk); #1;
        generate_stop = 0;
        // Wait for stop to complete
        repeat(3) @(posedge clk);
        #1;
        check(1'b1, 1'b1, 1'b0, "s2_done  ");

        // === Test reset during busy ===
        generate_start = 1;
        @(posedge clk); #1;
        generate_start = 0;
        // In the middle of start, assert reset
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(1'b1, 1'b1, 1'b0, "rst_mid  ");
        rst = 0;
        @(posedge clk); #1;

        // === Another complete start ===
        generate_start = 1;
        @(posedge clk); #1;
        generate_start = 0;
        check(1'b1, 1'b1, 1'b1, "r_start1 ");
        @(posedge clk); #1;
        check(1'b1, 1'b0, 1'b1, "r_start2 ");
        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b1, "r_start3 ");
        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b0, "r_start4 ");

        // === Another complete stop ===
        generate_stop = 1;
        @(posedge clk); #1;
        generate_stop = 0;
        check(1'b0, 1'b0, 1'b1, "r_stop1  ");
        @(posedge clk); #1;
        check(1'b1, 1'b0, 1'b1, "r_stop2  ");
        @(posedge clk); #1;
        check(1'b1, 1'b1, 1'b1, "r_stop3  ");
        @(posedge clk); #1;
        check(1'b1, 1'b1, 1'b0, "r_stop4  ");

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
