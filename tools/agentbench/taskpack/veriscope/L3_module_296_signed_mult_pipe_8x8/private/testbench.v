`timescale 1ns/1ps

module tb_signed_mult_pipe_8x8;

    reg clk;
    reg rst;
    reg signed [7:0] a;
    reg signed [7:0] b;
    reg valid_in;
    wire signed [15:0] product;
    wire valid_out;

    signed_mult_pipe_8x8 uut (
        .clk(clk),
        .rst(rst),
        .a(a),
        .b(b),
        .valid_in(valid_in),
        .product(product),
        .valid_out(valid_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_result;
        input signed [15:0] exp_product;
        input exp_valid;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (product === exp_product && valid_out === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - product=%0d (exp %0d), valid_out=%b (exp %b)",
                         test_num, test_desc, product, exp_product, valid_out, exp_valid);
            end
        end
    endtask

    initial begin
        $display("Testing Signed 8x8 Pipelined Multiplier...");

        // Initialize
        rst = 1; a = 0; b = 0; valid_in = 0;
        @(posedge clk); @(posedge clk);
        #1;
        check_result(16'sd0, 1'b0, "Reset state");

        rst = 0;
        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b0, "After reset release");

        // Test 1: Simple positive multiply 3 * 4 = 12
        // Cycle 0: input a=3, b=4, valid=1
        a = 8'sd3; b = 8'sd4; valid_in = 1;
        @(posedge clk);
        // Cycle 1: input registered in stage 1, no output yet
        #1; a = 8'sd0; b = 8'sd0; valid_in = 0;
        @(posedge clk);
        // Cycle 2: product appears at output
        #1;
        check_result(16'sd12, 1'b1, "3 * 4 = 12");

        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b0, "valid_out deasserted after");

        // Test 2: Negative * Positive: -5 * 7 = -35
        a = -8'sd5; b = 8'sd7; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd35, 1'b1, "-5 * 7 = -35");
        @(posedge clk);
        #1;

        // Test 3: Negative * Negative: -6 * -8 = 48
        a = -8'sd6; b = -8'sd8; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd48, 1'b1, "-6 * -8 = 48");
        @(posedge clk);
        #1;

        // Test 4: Zero multiply
        a = 8'sd0; b = 8'sd127; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b1, "0 * 127 = 0");
        @(posedge clk);
        #1;

        // Test 5: Max positive: 127 * 127 = 16129
        a = 8'sd127; b = 8'sd127; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd16129, 1'b1, "127 * 127 = 16129");
        @(posedge clk);
        #1;

        // Test 6: Max negative: -128 * -128 = 16384
        a = 8'sh80; b = 8'sh80; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd16384, 1'b1, "-128 * -128 = 16384");
        @(posedge clk);
        #1;

        // Test 7: -128 * 127 = -16256
        a = 8'sh80; b = 8'sd127; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd16256, 1'b1, "-128 * 127 = -16256");
        @(posedge clk);
        #1;

        // Test 8: 1 * 1 = 1
        a = 8'sd1; b = 8'sd1; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd1, 1'b1, "1 * 1 = 1");
        @(posedge clk);
        #1;

        // Test 9: -1 * -1 = 1
        a = -8'sd1; b = -8'sd1; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd1, 1'b1, "-1 * -1 = 1");
        @(posedge clk);
        #1;

        // Test 10: -1 * 1 = -1
        a = -8'sd1; b = 8'sd1; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd1, 1'b1, "-1 * 1 = -1");
        @(posedge clk);
        #1;

        // Test 11-15: Back-to-back operations (pipelining test)
        // Feed 5 consecutive multiplications
        a = 8'sd10; b = 8'sd20; valid_in = 1;  // 200
        @(posedge clk);
        #1; a = -8'sd3; b = 8'sd40; valid_in = 1;  // -120
        @(posedge clk);
        #1;
        check_result(16'sd200, 1'b1, "Pipeline: 10*20=200");

        a = 8'sd50; b = 8'sd2; valid_in = 1;   // 100
        @(posedge clk);
        #1;
        check_result(-16'sd120, 1'b1, "Pipeline: -3*40=-120");

        a = -8'sd7; b = -8'sd9; valid_in = 1;  // 63
        @(posedge clk);
        #1;
        check_result(16'sd100, 1'b1, "Pipeline: 50*2=100");

        a = 8'sd100; b = -8'sd1; valid_in = 1;  // -100
        @(posedge clk);
        #1;
        check_result(16'sd63, 1'b1, "Pipeline: -7*-9=63");

        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd100, 1'b1, "Pipeline: 100*-1=-100");

        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b0, "Pipeline: valid_out deasserted");

        // Test 16: Reset in the middle of pipeline
        a = 8'sd5; b = 8'sd5; valid_in = 1;
        @(posedge clk);
        #1; rst = 1;
        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b0, "Reset clears pipeline");
        rst = 0;
        a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        @(posedge clk);
        #1;

        // Test 17: valid_in=0 should propagate as valid_out=0
        // Note: product register still gets updated with the computation,
        // but valid_out=0 indicates the result is not meaningful
        a = 8'sd99; b = 8'sd99; valid_in = 0;
        @(posedge clk);
        @(posedge clk);
        #1;
        // Only check valid_out, product may contain stale computation
        test_num = test_num + 1;
        if (valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: valid_in=0 means valid_out=0 - valid_out=%b (exp 0)",
                     test_num, valid_out);
        end

        // Test 18: 64 * -2 = -128
        a = 8'sd64; b = -8'sd2; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd128, 1'b1, "64 * -2 = -128");
        @(posedge clk);
        #1;

        // Test 19: -128 * 1 = -128
        a = 8'sh80; b = 8'sd1; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(-16'sd128, 1'b1, "-128 * 1 = -128");
        @(posedge clk);
        #1;

        // Test 20: 0 * 0 = 0
        a = 8'sd0; b = 8'sd0; valid_in = 1;
        @(posedge clk);
        #1; a = 0; b = 0; valid_in = 0;
        @(posedge clk);
        #1;
        check_result(16'sd0, 1'b1, "0 * 0 = 0");
        @(posedge clk);
        #1;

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
