`timescale 1ns/1ps

module tb_mac_16bit;

    reg            clk;
    reg            rst;
    reg  signed [15:0] a;
    reg  signed [15:0] b;
    reg            valid_in;
    reg            clear_acc;
    wire signed [39:0] result;
    wire           valid_out;

    mac_16bit uut (
        .clk(clk),
        .rst(rst),
        .a(a),
        .b(b),
        .valid_in(valid_in),
        .clear_acc(clear_acc),
        .result(result),
        .valid_out(valid_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_result;
        input signed [39:0] exp_result;
        input               exp_valid;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (result === exp_result && valid_out === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - result=%0d (exp %0d), valid=%b (exp %b)",
                         test_num, test_desc, result, exp_result, valid_out, exp_valid);
            end
        end
    endtask

    reg signed [39:0] expected_acc;

    initial begin
        $display("Testing 16-bit Multiply-Accumulate Unit...");

        // Initialize
        rst = 1; a = 0; b = 0; valid_in = 0; clear_acc = 0;
        expected_acc = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_result(40'sd0, 1'b0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Simple multiply 10 * 20 = 200
        a = 16'sd10; b = 16'sd20; valid_in = 1; clear_acc = 0;
        @(posedge clk); #1;
        expected_acc = 40'sd200;
        check_result(expected_acc, 1'b1, "10 * 20 = 200");

        // Test 2: Accumulate: 200 + 30 * 40 = 200 + 1200 = 1400
        a = 16'sd30; b = 16'sd40; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd1400;
        check_result(expected_acc, 1'b1, "Acc: 200 + 30*40 = 1400");

        // Test 3: Hold when valid_in=0
        valid_in = 0;
        @(posedge clk); #1;
        check_result(expected_acc, 1'b0, "Hold: valid_in=0");

        // Test 4: Accumulate more: 1400 + 100 * (-5) = 1400 - 500 = 900
        a = 16'sd100; b = -16'sd5; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd900;
        check_result(expected_acc, 1'b1, "Acc: 1400 + 100*(-5) = 900");

        // Test 5: Clear accumulator
        clear_acc = 1; valid_in = 0;
        @(posedge clk); #1;
        expected_acc = 40'sd0;
        check_result(expected_acc, 1'b0, "Clear acc -> 0");

        // Test 6: clear_acc + valid_in: result = a*b (clear then accumulate)
        clear_acc = 1; valid_in = 1;
        a = 16'sd7; b = 16'sd8;
        @(posedge clk); #1;
        expected_acc = 40'sd56;
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "Clear+valid: 7*8 = 56");

        // Test 7: Negative * Negative
        a = -16'sd100; b = -16'sd200; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd56 + 40'sd20000;
        check_result(expected_acc, 1'b1, "Acc: 56 + (-100)*(-200) = 20056");

        // Test 8: Large values
        clear_acc = 1; valid_in = 1;
        a = 16'sd32767; b = 16'sd32767; // max positive * max positive
        @(posedge clk); #1;
        expected_acc = 40'sd1073676289; // 32767^2
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "32767 * 32767 = 1073676289");

        // Test 9: Accumulate max negative
        a = -16'sd32768; b = -16'sd32768; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = expected_acc + 40'sd1073741824; // (-32768)^2 = 1073741824
        check_result(expected_acc, 1'b1, "Acc + (-32768)^2");

        // Test 10: Max positive * max negative
        clear_acc = 1; valid_in = 1;
        a = 16'sd32767; b = -16'sd32768;
        @(posedge clk); #1;
        expected_acc = -40'sd1073709056; // 32767 * (-32768)
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "32767 * (-32768)");

        // Test 11: Zero multiply
        a = 16'sd0; b = 16'sd12345; valid_in = 1;
        @(posedge clk); #1;
        // Acc unchanged since 0 * anything = 0
        check_result(expected_acc, 1'b1, "0 * 12345 = 0, acc unchanged");

        // Test 12: Multiple accumulations
        clear_acc = 1; valid_in = 1;
        a = 16'sd1000; b = 16'sd1000;
        @(posedge clk); #1;
        expected_acc = 40'sd1000000;
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "Start: 1000*1000 = 1000000");

        a = 16'sd1000; b = 16'sd1000; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd2000000;
        check_result(expected_acc, 1'b1, "Acc: 2000000");

        a = 16'sd1000; b = 16'sd1000; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd3000000;
        check_result(expected_acc, 1'b1, "Acc: 3000000");

        a = 16'sd1000; b = 16'sd1000; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd4000000;
        check_result(expected_acc, 1'b1, "Acc: 4000000");

        // Test 13: Negative accumulation
        clear_acc = 1; valid_in = 1;
        a = -16'sd500; b = 16'sd300;
        @(posedge clk); #1;
        expected_acc = -40'sd150000;
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "-500*300 = -150000");

        a = -16'sd500; b = 16'sd300; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = -40'sd300000;
        check_result(expected_acc, 1'b1, "Acc: -300000");

        // Test 14: 1 * 1 accumulation
        clear_acc = 1; valid_in = 1;
        a = 16'sd1; b = 16'sd1;
        @(posedge clk); #1;
        expected_acc = 40'sd1;
        clear_acc = 0;
        check_result(expected_acc, 1'b1, "1*1=1");

        a = 16'sd1; b = 16'sd1; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd2;
        check_result(expected_acc, 1'b1, "Acc: 2");

        // Test 15: Reset during accumulation
        a = 16'sd100; b = 16'sd100; valid_in = 1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        expected_acc = 40'sd0;
        check_result(expected_acc, 1'b0, "Reset clears accumulator");

        rst = 0; valid_in = 0; clear_acc = 0;
        @(posedge clk); #1;

        // Test 16: -1 * -1 = 1
        clear_acc = 0; valid_in = 1;
        a = -16'sd1; b = -16'sd1;
        @(posedge clk); #1;
        expected_acc = 40'sd1;
        check_result(expected_acc, 1'b1, "-1 * -1 = 1");

        // Test 17: Subtract via accumulation: 1 + (-2)*1 = -1
        a = -16'sd2; b = 16'sd1; valid_in = 1;
        @(posedge clk); #1;
        expected_acc = -40'sd1;
        check_result(expected_acc, 1'b1, "Acc: 1 + (-2)*1 = -1");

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
