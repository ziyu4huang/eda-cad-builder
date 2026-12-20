`timescale 1ns/1ps

module tb_moving_avg_4;

    reg clk, rst, valid;
    reg [7:0] data_in;
    wire [7:0] avg_out;

    moving_avg_4 uut(.clk(clk), .rst(rst), .data_in(data_in), .valid(valid), .avg_out(avg_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; valid = 0; data_in = 8'd0;
        #20;
        rst = 0;

        // After reset, avg_out should be 0 (all samples are 0)
        #10;
        if (avg_out === 8'd0) begin
            $display("[PASS] avg_out=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: avg_out=%0d, expected 0", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 100: window = {100, 0, 0, 0}, avg = 100/4 = 25
        valid = 1; data_in = 8'd100;
        #10;
        if (avg_out === 8'd25) begin
            $display("[PASS] avg_out=25 after sample 100 (window: 100,0,0,0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 25", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 200: window = {200, 100, 0, 0}, avg = 300/4 = 75
        data_in = 8'd200;
        #10;
        if (avg_out === 8'd75) begin
            $display("[PASS] avg_out=75 after sample 200 (window: 200,100,0,0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 75", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 50: window = {50, 200, 100, 0}, avg = 350/4 = 87
        data_in = 8'd50;
        #10;
        if (avg_out === 8'd87) begin
            $display("[PASS] avg_out=87 after sample 50 (window: 50,200,100,0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 87", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 150: window = {150, 50, 200, 100}, avg = 500/4 = 125
        data_in = 8'd150;
        #10;
        if (avg_out === 8'd125) begin
            $display("[PASS] avg_out=125 after sample 150 (window: 150,50,200,100)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 125", avg_out);
            fail_count = fail_count + 1;
        end

        // Test valid=0: feed 255 but valid=0, avg should hold at 125
        valid = 0; data_in = 8'd255;
        #10;
        if (avg_out === 8'd125) begin
            $display("[PASS] avg_out=125 holds when valid=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 125 (valid=0)", avg_out);
            fail_count = fail_count + 1;
        end

        // Another cycle with valid=0
        #10;
        if (avg_out === 8'd125) begin
            $display("[PASS] avg_out=125 still holds when valid=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 125", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 10: window = {10, 150, 50, 200}, avg = 410/4 = 102
        valid = 1; data_in = 8'd10;
        #10;
        if (avg_out === 8'd102) begin
            $display("[PASS] avg_out=102 after sample 10 (window: 10,150,50,200)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 102", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 10: window = {10, 10, 150, 50}, avg = 220/4 = 55
        data_in = 8'd10;
        #10;
        if (avg_out === 8'd55) begin
            $display("[PASS] avg_out=55 after sample 10 (window: 10,10,150,50)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 55", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 10: window = {10, 10, 10, 150}, avg = 180/4 = 45
        data_in = 8'd10;
        #10;
        if (avg_out === 8'd45) begin
            $display("[PASS] avg_out=45 after sample 10 (window: 10,10,10,150)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 45", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 10: window = {10, 10, 10, 10}, avg = 40/4 = 10
        data_in = 8'd10;
        #10;
        if (avg_out === 8'd10) begin
            $display("[PASS] avg_out=10 after all samples are 10");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 10", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 255: window = {255, 10, 10, 10}, avg = 285/4 = 71
        data_in = 8'd255;
        #10;
        if (avg_out === 8'd71) begin
            $display("[PASS] avg_out=71 after sample 255 (window: 255,10,10,10)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 71", avg_out);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        if (avg_out === 8'd0) begin
            $display("[PASS] avg_out=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d after reset, expected 0", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 40 after reset: window = {40, 0, 0, 0}, avg = 40/4 = 10
        data_in = 8'd40;
        #10;
        if (avg_out === 8'd10) begin
            $display("[PASS] avg_out=10 after post-reset sample 40");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 10", avg_out);
            fail_count = fail_count + 1;
        end

        // Feed sample 80: window = {80, 40, 0, 0}, avg = 120/4 = 30
        data_in = 8'd80;
        #10;
        if (avg_out === 8'd30) begin
            $display("[PASS] avg_out=30 after sample 80 (window: 80,40,0,0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] avg_out=%0d, expected 30", avg_out);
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
