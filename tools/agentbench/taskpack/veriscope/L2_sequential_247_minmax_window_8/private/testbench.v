`timescale 1ns/1ps

module tb_minmax_window_8;

    reg clk, rst;
    reg [7:0] data_in;
    reg valid;
    wire [7:0] min_val, max_val;

    minmax_window_8 uut(.clk(clk), .rst(rst), .data_in(data_in), .valid(valid),
                         .min_val(min_val), .max_val(max_val));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_min;
        input [7:0] exp_max;
        input [255:0] msg;
        begin
            if (min_val === exp_min && max_val === exp_max) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: min=%0d (exp %0d), max=%0d (exp %0d)",
                         msg, min_val, exp_min, max_val, exp_max);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; valid = 0; data_in = 8'd0;
        #20;
        rst = 0;
        #10;
        check(8'd0, 8'd0, "after reset: min=0, max=0");

        // ====== Test 1: Feed sample 50 ======
        // Buffer: {50,0,0,0,0,0,0,0} -> min=0, max=50
        valid = 1; data_in = 8'd50;
        #10;
        check(8'd0, 8'd50, "sample 50: min=0, max=50");

        // ====== Test 2: Feed sample 100 ======
        // Buffer: {50,100,0,0,0,0,0,0} -> min=0, max=100
        data_in = 8'd100;
        #10;
        check(8'd0, 8'd100, "sample 100: min=0, max=100");

        // ====== Test 3: Feed sample 30 ======
        // Buffer: {50,100,30,0,0,0,0,0} -> min=0, max=100
        data_in = 8'd30;
        #10;
        check(8'd0, 8'd100, "sample 30: min=0, max=100");

        // ====== Test 4: Feed sample 200 ======
        // Buffer: {50,100,30,200,0,0,0,0} -> min=0, max=200
        data_in = 8'd200;
        #10;
        check(8'd0, 8'd200, "sample 200: min=0, max=200");

        // ====== Test 5: Feed sample 10 ======
        // Buffer: {50,100,30,200,10,0,0,0} -> min=0, max=200
        data_in = 8'd10;
        #10;
        check(8'd0, 8'd200, "sample 10: min=0, max=200");

        // ====== Test 6: Feed sample 80 ======
        // Buffer: {50,100,30,200,10,80,0,0} -> min=0, max=200
        data_in = 8'd80;
        #10;
        check(8'd0, 8'd200, "sample 80: min=0, max=200");

        // ====== Test 7: Feed sample 150 ======
        // Buffer: {50,100,30,200,10,80,150,0} -> min=0, max=200
        data_in = 8'd150;
        #10;
        check(8'd0, 8'd200, "sample 150: min=0, max=200");

        // ====== Test 8: Feed sample 60, buffer now full ======
        // Buffer: {50,100,30,200,10,80,150,60} -> min=10, max=200
        data_in = 8'd60;
        #10;
        check(8'd10, 8'd200, "sample 60 (full): min=10, max=200");

        // ====== Test 9: Overwrite oldest (50 -> 5) ======
        // Buffer: {5,100,30,200,10,80,150,60} -> min=5, max=200
        data_in = 8'd5;
        #10;
        check(8'd5, 8'd200, "replace 50 with 5: min=5, max=200");

        // ====== Test 10: valid=0 holds values ======
        valid = 0; data_in = 8'd255;
        #10;
        check(8'd5, 8'd200, "valid=0: holds min=5, max=200");

        #10;
        check(8'd5, 8'd200, "valid=0: still holds");

        // ====== Test 11: Overwrite 100 with 3 ======
        // Buffer: {5,3,30,200,10,80,150,60} -> min=3, max=200
        valid = 1; data_in = 8'd3;
        #10;
        check(8'd3, 8'd200, "replace 100 with 3: min=3, max=200");

        // ====== Test 12: Overwrite 30 with 250 ======
        // Buffer: {5,3,250,200,10,80,150,60} -> min=3, max=250
        data_in = 8'd250;
        #10;
        check(8'd3, 8'd250, "replace 30 with 250: min=3, max=250");

        // ====== Test 13: Overwrite 200 with 40 ======
        // Buffer: {5,3,250,40,10,80,150,60} -> min=3, max=250
        data_in = 8'd40;
        #10;
        check(8'd3, 8'd250, "replace 200 with 40: min=3, max=250");

        // ====== Test 14: Reset ======
        rst = 1;
        #10;
        rst = 0;
        valid = 0;
        check(8'd0, 8'd0, "reset: min=0, max=0");

        // ====== Test 15: All same values ======
        valid = 1; data_in = 8'd42;
        #10;
        check(8'd0, 8'd42, "first 42: min=0, max=42");

        // Fill buffer with 42
        #10; #10; #10; #10; #10; #10;
        #10;
        check(8'd42, 8'd42, "all 42: min=42, max=42");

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
