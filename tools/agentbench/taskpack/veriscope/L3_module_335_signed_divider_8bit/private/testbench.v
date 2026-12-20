`timescale 1ns/1ps

module tb_signed_div_8bit;

    reg clk;
    reg rst;
    reg start;
    reg signed [7:0] dividend;
    reg signed [7:0] divisor;
    wire signed [7:0] quotient;
    wire signed [7:0] remainder;
    wire done;
    wire div_by_zero;

    signed_div_8bit uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .done(done),
        .div_by_zero(div_by_zero)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer wait_count;

    task do_divide;
        input signed [7:0] a;
        input signed [7:0] b;
        input signed [7:0] exp_q;
        input signed [7:0] exp_r;
        input exp_dbz;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            dividend = a;
            divisor = b;
            start = 1;
            @(posedge clk); #1;
            start = 0;
            // Wait for done
            wait_count = 0;
            while (done !== 1'b1 && wait_count < 20) begin
                @(posedge clk); #1;
                wait_count = wait_count + 1;
            end
            if (done !== 1'b1) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - done never asserted", test_num, desc);
            end else if (quotient === exp_q && remainder === exp_r && div_by_zero === exp_dbz) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  q=%0d (exp %0d), r=%0d (exp %0d), dbz=%b (exp %b)",
                         quotient, exp_q, remainder, exp_r, div_by_zero, exp_dbz);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Signed Sequential Divider...");

        // Reset
        rst = 1; start = 0; dividend = 0; divisor = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test basic positive division
        do_divide(8'sd20, 8'sd4, 8'sd5, 8'sd0, 1'b0, "20/4=5 r0");
        do_divide(8'sd7,  8'sd2, 8'sd3, 8'sd1, 1'b0, "7/2=3 r1");
        do_divide(8'sd1,  8'sd1, 8'sd1, 8'sd0, 1'b0, "1/1=1 r0");
        do_divide(8'sd0,  8'sd5, 8'sd0, 8'sd0, 1'b0, "0/5=0 r0");
        do_divide(8'sd127, 8'sd1, 8'sd127, 8'sd0, 1'b0, "127/1=127 r0");
        do_divide(8'sd100, 8'sd10, 8'sd10, 8'sd0, 1'b0, "100/10=10 r0");
        do_divide(8'sd100, 8'sd7, 8'sd14, 8'sd2, 1'b0, "100/7=14 r2");

        // Signed: negative dividend
        // -7/2 = -3 r -1 (truncation toward zero)
        do_divide(-8'sd7, 8'sd2, -8'sd3, -8'sd1, 1'b0, "-7/2=-3 r-1");
        do_divide(-8'sd20, 8'sd4, -8'sd5, 8'sd0, 1'b0, "-20/4=-5 r0");
        do_divide(-8'sd1, 8'sd1, -8'sd1, 8'sd0, 1'b0, "-1/1=-1 r0");

        // Signed: negative divisor
        do_divide(8'sd7, -8'sd2, -8'sd3, 8'sd1, 1'b0, "7/-2=-3 r1");
        do_divide(8'sd20, -8'sd4, -8'sd5, 8'sd0, 1'b0, "20/-4=-5 r0");

        // Both negative
        do_divide(-8'sd7, -8'sd2, 8'sd3, -8'sd1, 1'b0, "-7/-2=3 r-1");
        do_divide(-8'sd20, -8'sd4, 8'sd5, 8'sd0, 1'b0, "-20/-4=5 r0");

        // Divide by zero
        do_divide(8'sd10, 8'sd0, 8'sd0, 8'sd0, 1'b1, "10/0 div_by_zero");
        do_divide(-8'sd5, 8'sd0, 8'sd0, 8'sd0, 1'b1, "-5/0 div_by_zero");

        // Edge: -128 (min value)
        do_divide(-8'sd128, 8'sd1, -8'sd128, 8'sd0, 1'b0, "-128/1=-128 r0");
        do_divide(-8'sd128, -8'sd1, -8'sd128, 8'sd0, 1'b0, "-128/-1=-128 r0");
        // Note: -128/-1 in 8-bit signed overflows to -128 (same as C behavior)

        do_divide(-8'sd128, 8'sd2, -8'sd64, 8'sd0, 1'b0, "-128/2=-64 r0");
        do_divide(-8'sd128, 8'sd3, -8'sd42, -8'sd2, 1'b0, "-128/3=-42 r-2");

        // Large dividend / large divisor
        do_divide(8'sd127, 8'sd127, 8'sd1, 8'sd0, 1'b0, "127/127=1 r0");
        do_divide(8'sd127, 8'sd2, 8'sd63, 8'sd1, 1'b0, "127/2=63 r1");

        // Dividend smaller than divisor
        do_divide(8'sd3, 8'sd7, 8'sd0, 8'sd3, 1'b0, "3/7=0 r3");
        do_divide(-8'sd3, 8'sd7, 8'sd0, -8'sd3, 1'b0, "-3/7=0 r-3");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
