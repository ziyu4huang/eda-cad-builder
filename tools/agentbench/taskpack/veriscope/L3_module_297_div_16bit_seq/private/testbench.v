`timescale 1ns/1ps

module tb_div_16bit_seq;

    reg clk;
    reg rst;
    reg start;
    reg [15:0] dividend;
    reg [15:0] divisor;
    wire [15:0] quotient;
    wire [15:0] remainder;
    wire done;
    wire busy;

    div_16bit_seq uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .done(done),
        .busy(busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task do_divide;
        input [15:0] t_dividend;
        input [15:0] t_divisor;
        input [15:0] exp_quotient;
        input [15:0] exp_remainder;
        input [255:0] test_desc;
        integer timeout_cnt;
        begin
            test_num = test_num + 1;
            @(posedge clk);
            #1;
            dividend = t_dividend;
            divisor = t_divisor;
            start = 1;
            @(posedge clk);
            #1;
            start = 0;
            // Wait for done
            timeout_cnt = 0;
            while (!done && timeout_cnt < 50) begin
                @(posedge clk);
                #1;
                timeout_cnt = timeout_cnt + 1;
            end
            #1;
            if (!done) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - Timeout waiting for done", test_num, test_desc);
            end else if (quotient === exp_quotient && remainder === exp_remainder) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - Q=%0d (exp %0d), R=%0d (exp %0d)",
                         test_num, test_desc, quotient, exp_quotient, remainder, exp_remainder);
            end
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing Unsigned 16-bit Sequential Divider...");

        // Initialize
        rst = 1; start = 0; dividend = 0; divisor = 0;
        @(posedge clk); @(posedge clk);
        rst = 0;
        @(posedge clk);

        // Test 1: Simple division 100 / 10 = 10 rem 0
        do_divide(16'd100, 16'd10, 16'd10, 16'd0, "100 / 10");

        // Test 2: Division with remainder 100 / 7 = 14 rem 2
        do_divide(16'd100, 16'd7, 16'd14, 16'd2, "100 / 7");

        // Test 3: Dividend < Divisor: 5 / 10 = 0 rem 5
        do_divide(16'd5, 16'd10, 16'd0, 16'd5, "5 / 10");

        // Test 4: Equal operands: 42 / 42 = 1 rem 0
        do_divide(16'd42, 16'd42, 16'd1, 16'd0, "42 / 42");

        // Test 5: Divide by 1: 12345 / 1 = 12345 rem 0
        do_divide(16'd12345, 16'd1, 16'd12345, 16'd0, "12345 / 1");

        // Test 6: Divide by zero: quotient = FFFF, remainder = dividend
        do_divide(16'd100, 16'd0, 16'hFFFF, 16'd100, "100 / 0 (div by zero)");

        // Test 7: Max dividend: 65535 / 1 = 65535 rem 0
        do_divide(16'd65535, 16'd1, 16'd65535, 16'd0, "65535 / 1");

        // Test 8: Max / Max: 65535 / 65535 = 1 rem 0
        do_divide(16'd65535, 16'd65535, 16'd1, 16'd0, "65535 / 65535");

        // Test 9: 65535 / 2 = 32767 rem 1
        do_divide(16'd65535, 16'd2, 16'd32767, 16'd1, "65535 / 2");

        // Test 10: 0 / 5 = 0 rem 0
        do_divide(16'd0, 16'd5, 16'd0, 16'd0, "0 / 5");

        // Test 11: 256 / 16 = 16 rem 0
        do_divide(16'd256, 16'd16, 16'd16, 16'd0, "256 / 16");

        // Test 12: 1000 / 3 = 333 rem 1
        do_divide(16'd1000, 16'd3, 16'd333, 16'd1, "1000 / 3");

        // Test 13: 65535 / 256 = 255 rem 255
        do_divide(16'd65535, 16'd256, 16'd255, 16'd255, "65535 / 256");

        // Test 14: 1 / 1 = 1 rem 0
        do_divide(16'd1, 16'd1, 16'd1, 16'd0, "1 / 1");

        // Test 15: 1 / 65535 = 0 rem 1
        do_divide(16'd1, 16'd65535, 16'd0, 16'd1, "1 / 65535");

        // Test 16: Power of 2: 1024 / 32 = 32 rem 0
        do_divide(16'd1024, 16'd32, 16'd32, 16'd0, "1024 / 32");

        // Test 17: 50000 / 123 = 406 rem 62
        do_divide(16'd50000, 16'd123, 16'd406, 16'd62, "50000 / 123");

        // Test 18: 32768 / 100 = 327 rem 68
        do_divide(16'd32768, 16'd100, 16'd327, 16'd68, "32768 / 100");

        // Test 19: 0 / 0 (divide by zero)
        do_divide(16'd0, 16'd0, 16'hFFFF, 16'd0, "0 / 0 (div by zero)");

        // Test 20: 255 / 17 = 15 rem 0
        do_divide(16'd255, 16'd17, 16'd15, 16'd0, "255 / 17");

        // Test 21: 10000 / 1000 = 10 rem 0
        do_divide(16'd10000, 16'd1000, 16'd10, 16'd0, "10000 / 1000");

        // Test 22: Verify busy is not asserted after completion
        test_num = test_num + 1;
        #1;
        if (busy === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: busy should be 0 after division", test_num);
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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
