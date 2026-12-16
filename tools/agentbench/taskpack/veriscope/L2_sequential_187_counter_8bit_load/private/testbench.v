`timescale 1ns/1ps

module tb_counter_8bit_load;
    reg clk, rst, load, enable;
    reg [7:0] data_in;
    wire [7:0] count;
    integer pass_count = 0;
    integer fail_count = 0;

    counter_8bit_load uut(.clk(clk), .rst(rst), .load(load),
                          .data_in(data_in), .enable(enable), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input [7:0] expected);
        begin
        @(posedge clk); #1;
        if (count === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] count=%0d (expected %0d)", count, expected);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] count=%0d (expected %0d)", count, expected);
        end
        end
    endtask

    initial begin
        // Initialize and reset
        rst = 1; load = 0; enable = 0; data_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, count=0
        if (count === 8'd0) begin pass_count = pass_count + 1; $display("[PASS] Reset: count=0"); end
        else begin fail_count = fail_count + 1; $display("[FAIL] Reset: count=%0d expected 0", count); end

        // Release reset
        rst = 0;

        // Test 2: Enable off, count holds at 0
        enable = 0;
        check(8'd0);

        // Test 3-7: Enable on, count up 1..5
        enable = 1;
        check(8'd1);
        check(8'd2);
        check(8'd3);
        check(8'd4);
        check(8'd5);

        // Test 8: Disable, hold at 5
        enable = 0;
        check(8'd5);

        // Test 9: Load value 100
        load = 1; data_in = 8'd100;
        check(8'd100);

        // Test 10: Release load, enable count
        load = 0; enable = 1;
        check(8'd101);

        // Test 11-12: Continue counting
        check(8'd102);
        check(8'd103);

        // Test 13: Load value 250
        load = 1; data_in = 8'd250;
        check(8'd250);

        // Test 14-17: Count up from 250 toward wrap
        load = 0; enable = 1;
        check(8'd251);
        check(8'd252);
        check(8'd253);
        check(8'd254);

        // Test 18: Count to 255
        check(8'd255);

        // Test 19: Wrap around to 0
        check(8'd0);

        // Test 20: Continue after wrap
        check(8'd1);

        // Test 21: Reset while counting
        rst = 1;
        check(8'd0);

        // Test 22: Release reset, load value
        rst = 0; load = 1; data_in = 8'hAB;
        check(8'hAB);

        // Test 23: Load has priority over enable
        load = 1; enable = 1; data_in = 8'h55;
        check(8'h55);

        // Test 24: Release load, count continues
        load = 0;
        check(8'h56);

        // Summary
        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
