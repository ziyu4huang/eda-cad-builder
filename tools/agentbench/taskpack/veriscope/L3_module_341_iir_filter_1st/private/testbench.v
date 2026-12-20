`timescale 1ns/1ps

module tb_iir_1st_order;

    reg            clk;
    reg            rst;
    reg  signed [7:0] x_in;
    reg  signed [7:0] a_coeff;
    reg  signed [7:0] b_coeff;
    reg            data_valid;
    wire signed [7:0] y_out;
    wire           out_valid;

    iir_1st_order uut (
        .clk(clk),
        .rst(rst),
        .x_in(x_in),
        .a_coeff(a_coeff),
        .b_coeff(b_coeff),
        .data_valid(data_valid),
        .y_out(y_out),
        .out_valid(out_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_result;
        input signed [7:0] exp_y;
        input exp_valid;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (y_out === exp_y && out_valid === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - y_out=%0d (exp %0d), out_valid=%b (exp %b)",
                         test_num, test_desc, y_out, exp_y, out_valid, exp_valid);
            end
        end
    endtask

    // Helper function to compute expected output
    // a*x >> 7 + b*y_prev >> 7, saturated to [-128, 127]
    reg signed [15:0] calc_ax, calc_by, calc_sum;
    reg signed [7:0] calc_result;
    reg signed [7:0] y_model; // model y_prev

    initial begin
        $display("Testing First-Order IIR Filter...");

        // Initialize
        rst = 1; x_in = 0; a_coeff = 0; b_coeff = 0; data_valid = 0;
        y_model = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_result(8'sd0, 1'b0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Unity pass-through (a=127 ~= 0.99, b=0)
        // a=127 means gain ~1, b=0 means no feedback
        a_coeff = 8'sd127; b_coeff = 8'sd0;
        x_in = 8'sd64; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 127*64 = 8128, >>7 = 63. b*y_prev = 0. Sum = 63. Saturated = 63.
        y_model = 8'sd63;
        check_result(8'sd63, 1'b1, "Unity gain a=127, x=64 -> 63");

        // Test 2: data_valid low -> hold
        data_valid = 0;
        @(posedge clk); #1;
        check_result(8'sd63, 1'b0, "Hold when data_valid=0");

        // Test 3: Negative input
        x_in = -8'sd100; data_valid = 1;
        a_coeff = 8'sd127; b_coeff = 8'sd0;
        @(posedge clk); #1;
        // a*x = 127*(-100) = -12700, >>7 = -100 (arithmetic). Sum = -100. No saturation.
        y_model = -8'sd100;
        check_result(-8'sd100, 1'b1, "Negative input a=127, x=-100 -> -100");

        // Test 4: With feedback, b = 64 (~0.5)
        // y_prev = -100, x = 50, a = 64, b = 64
        a_coeff = 8'sd64; b_coeff = 8'sd64;
        x_in = 8'sd50; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 64*50 = 3200, >>7 = 25
        // b*y_prev = 64*(-100) = -6400, >>7 = -50
        // sum = 25 + (-50) = -25
        y_model = -8'sd25;
        check_result(-8'sd25, 1'b1, "Feedback: a=64,b=64,x=50,yprev=-100 -> -25");

        // Test 5: Continue feedback
        // y_prev = -25, x = 50, a = 64, b = 64
        x_in = 8'sd50; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 64*50 = 3200, >>7 = 25
        // b*y_prev = 64*(-25) = -1600, >>7 = -13 (arithmetic right shift: -1600/128 = -12.5, floor = -13)
        // sum = 25 + (-13) = 12
        y_model = 8'sd12;
        check_result(8'sd12, 1'b1, "Feedback cont: x=50,yprev=-25 -> 12");

        // Test 6: Saturation positive
        a_coeff = 8'sd127; b_coeff = 8'sd127;
        x_in = 8'sd127; data_valid = 1;
        // y_prev = 12
        @(posedge clk); #1;
        // a*x = 127*127 = 16129, >>7 = 126
        // b*y_prev = 127*12 = 1524, >>7 = 11
        // sum = 126 + 11 = 137 -> saturate to 127
        y_model = 8'sd127;
        check_result(8'sd127, 1'b1, "Positive saturation -> 127");

        // Test 7: Saturation negative
        a_coeff = 8'sd127; b_coeff = 8'sd0;
        x_in = -8'sd128; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 127*(-128) = -16256, >>7 = -127. b*y_prev = 0. Sum = -127.
        y_model = -8'sd127;
        check_result(-8'sd127, 1'b1, "Near negative limit: 127*(-128)>>7 = -127");

        // Test 8: Both negative coefficients
        a_coeff = -8'sd64; b_coeff = -8'sd64;
        x_in = 8'sd100; data_valid = 1;
        // y_prev = -127
        @(posedge clk); #1;
        // a*x = (-64)*100 = -6400, >>7 = -50
        // b*y_prev = (-64)*(-127) = 8128, >>7 = 63
        // sum = -50 + 63 = 13
        y_model = 8'sd13;
        check_result(8'sd13, 1'b1, "Negative coeffs: a=-64,b=-64 -> 13");

        // Test 9: Zero input
        a_coeff = 8'sd64; b_coeff = 8'sd64;
        x_in = 8'sd0; data_valid = 1;
        // y_prev = 13
        @(posedge clk); #1;
        // a*x = 0, b*y_prev = 64*13 = 832, >>7 = 6
        // sum = 0 + 6 = 6
        y_model = 8'sd6;
        check_result(8'sd6, 1'b1, "Zero input, feedback only -> 6");

        // Test 10: Zero coefficients
        a_coeff = 8'sd0; b_coeff = 8'sd0;
        x_in = 8'sd100; data_valid = 1;
        @(posedge clk); #1;
        y_model = 8'sd0;
        check_result(8'sd0, 1'b1, "Zero coefficients -> 0");

        // Test 11: Reset mid-operation
        a_coeff = 8'sd127; b_coeff = 8'sd0;
        x_in = 8'sd50; data_valid = 1;
        @(posedge clk); #1;
        // Don't check, just advance
        rst = 1;
        @(posedge clk); #1;
        y_model = 8'sd0;
        check_result(8'sd0, 1'b0, "Reset clears state");

        rst = 0;
        data_valid = 0;
        @(posedge clk); #1;

        // Test 12: After reset, y_prev should be 0
        a_coeff = 8'sd0; b_coeff = 8'sd127;
        x_in = 8'sd0; data_valid = 1;
        @(posedge clk); #1;
        // b*y_prev = 127*0 = 0
        y_model = 8'sd0;
        check_result(8'sd0, 1'b1, "After reset, y_prev=0 confirmed");

        // Test 13: Maximum positive saturation
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        a_coeff = 8'sd127; b_coeff = 8'sd127;
        x_in = 8'sd127; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 127*127=16129, >>7=126. b*y_prev=127*0=0. sum=126
        y_model = 8'sd126;
        check_result(8'sd126, 1'b1, "First step: 127*127>>7 = 126");

        x_in = 8'sd127; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 127*127=16129, >>7=126. b*y_prev=127*126=16002, >>7=125. sum=251 -> sat 127
        y_model = 8'sd127;
        check_result(8'sd127, 1'b1, "Second step saturates to 127");

        // Test 14: Maximum negative saturation
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        a_coeff = -8'sd128; b_coeff = -8'sd128;
        x_in = 8'sd127; data_valid = 1;
        @(posedge clk); #1;
        // a*x = (-128)*127 = -16256, >>7 = -128 (arithmetic). b*y_prev = 0. sum = -128.
        y_model = -8'sd128;
        check_result(-8'sd128, 1'b1, "Negative sat: -128*127>>7 = -128");

        // Test 15: Multiple valid pulses
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        a_coeff = 8'sd64; b_coeff = 8'sd32;
        x_in = 8'sd100; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 64*100=6400, >>7=50. b*0=0. sum=50
        check_result(8'sd50, 1'b1, "Multi-step 1: x=100 -> 50");

        x_in = 8'sd100; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 64*100=6400, >>7=50. b*y=32*50=1600, >>7=12. sum=62
        check_result(8'sd62, 1'b1, "Multi-step 2: x=100,yprev=50 -> 62");

        x_in = 8'sd100; data_valid = 1;
        @(posedge clk); #1;
        // a*x = 50. b*y=32*62=1984, >>7=15. sum=65
        check_result(8'sd65, 1'b1, "Multi-step 3: x=100,yprev=62 -> 65");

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
