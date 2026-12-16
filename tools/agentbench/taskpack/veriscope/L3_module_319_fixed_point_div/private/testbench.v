`timescale 1ns/1ps

module tb_fixed_point_div;

    reg clk;
    reg rst;
    reg start;
    reg [15:0] dividend;
    reg [15:0] divisor;
    wire [15:0] quotient;
    wire done;

    fixed_point_div uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer wait_count;

    task check_result;
        input [15:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (quotient === expected && done === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - quotient=0x%04h (exp 0x%04h), done=%b",
                         test_num, test_desc, quotient, expected, done);
            end
        end
    endtask

    task run_div;
        input [15:0] dvd;
        input [15:0] dvs;
        begin
            @(posedge clk);
            #1;
            dividend = dvd;
            divisor = dvs;
            start = 1;
            @(posedge clk);
            #1;
            start = 0;
            // Wait for done
            wait_count = 0;
            while (!done && wait_count < 30) begin
                @(posedge clk);
                #1;
                wait_count = wait_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit Fixed-Point Divider (8.8)...");

        // Initialize
        rst = 1; start = 0; dividend = 0; divisor = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // Test 1: 1.0 / 1.0 = 1.0
        // 1.0 = 0x0100, expected: (0x0100 << 8) / 0x0100 = 0x10000 / 0x100 = 0x100
        run_div(16'h0100, 16'h0100);
        check_result(16'h0100, "1.0 / 1.0 = 1.0");

        // Test 2: done deasserts
        @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after one cycle", test_num);
        end

        // Test 3: 2.0 / 1.0 = 2.0
        // (0x0200 << 8) / 0x0100 = 0x20000 / 0x100 = 0x200
        run_div(16'h0200, 16'h0100);
        check_result(16'h0200, "2.0 / 1.0 = 2.0");

        // Test 4: 1.0 / 2.0 = 0.5
        // (0x0100 << 8) / 0x0200 = 0x10000 / 0x200 = 0x80
        run_div(16'h0100, 16'h0200);
        check_result(16'h0080, "1.0 / 2.0 = 0.5");

        // Test 5: 3.0 / 2.0 = 1.5
        // (0x0300 << 8) / 0x0200 = 0x30000 / 0x200 = 0x180
        run_div(16'h0300, 16'h0200);
        check_result(16'h0180, "3.0 / 2.0 = 1.5");

        // Test 6: 1.0 / 4.0 = 0.25
        // (0x0100 << 8) / 0x0400 = 0x10000 / 0x400 = 0x40
        run_div(16'h0100, 16'h0400);
        check_result(16'h0040, "1.0 / 4.0 = 0.25");

        // Test 7: 10.0 / 4.0 = 2.5
        // (0x0A00 << 8) / 0x0400 = 0xA0000 / 0x400 = 0x280
        run_div(16'h0A00, 16'h0400);
        check_result(16'h0280, "10.0 / 4.0 = 2.5");

        // Test 8: 0.5 / 0.25 = 2.0
        // (0x0080 << 8) / 0x0040 = 0x8000 / 0x40 = 0x200
        run_div(16'h0080, 16'h0040);
        check_result(16'h0200, "0.5 / 0.25 = 2.0");

        // Test 9: Divide by zero -> 0xFFFF
        run_div(16'h0100, 16'h0000);
        check_result(16'hFFFF, "1.0 / 0 = max (saturate)");

        // Test 10: 0 / 1.0 = 0
        run_div(16'h0000, 16'h0100);
        check_result(16'h0000, "0.0 / 1.0 = 0.0");

        // Test 11: 5.0 / 2.0 = 2.5
        // (0x0500 << 8) / 0x0200 = 0x50000 / 0x200 = 0x280
        run_div(16'h0500, 16'h0200);
        check_result(16'h0280, "5.0 / 2.0 = 2.5");

        // Test 12: 1.0 / 3.0 ~ 0.333...
        // (0x0100 << 8) / 0x0300 = 65536 / 768 = 85 = 0x55 (truncated)
        run_div(16'h0100, 16'h0300);
        check_result(16'h0055, "1.0 / 3.0 ~ 0.333 (truncated)");

        // Test 13: 100.0 / 10.0 = 10.0
        // 100.0 = 0x6400, 10.0 = 0x0A00
        // (0x6400 << 8) / 0x0A00 = 0x640000 / 0x0A00 = 0x0A00
        run_div(16'h6400, 16'h0A00);
        check_result(16'h0A00, "100.0 / 10.0 = 10.0");

        // Test 14: 7.5 / 2.5 = 3.0
        // 7.5 = 0x0780, 2.5 = 0x0280
        // (0x0780 << 8) / 0x0280 = 0x78000 / 0x280 = 0x300
        run_div(16'h0780, 16'h0280);
        check_result(16'h0300, "7.5 / 2.5 = 3.0");

        // Test 15: 0.5 / 1.0 = 0.5
        // (0x0080 << 8) / 0x0100 = 0x8000 / 0x100 = 0x80
        run_div(16'h0080, 16'h0100);
        check_result(16'h0080, "0.5 / 1.0 = 0.5");

        // Test 16: Reset during computation
        @(posedge clk);
        #1;
        dividend = 16'h0500;
        divisor = 16'h0100;
        start = 1;
        @(posedge clk);
        #1;
        start = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk); @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset should clear done", test_num);
        end

        // Test 17: Post-reset computation
        run_div(16'h0400, 16'h0200);
        check_result(16'h0200, "Post-reset: 4.0/2.0=2.0");

        // Test 18: Small values: 0.00390625 / 0.00390625 = 1.0
        // 0.00390625 = 1/256 = 0x0001
        // (0x0001 << 8) / 0x0001 = 256 / 1 = 256 = 0x0100
        run_div(16'h0001, 16'h0001);
        check_result(16'h0100, "min / min = 1.0");

        // Test 19: 255.99609375 / 1.0 = 255.99609375
        // 0xFFFF / 0x0100 -> (0xFFFF << 8) / 0x100 = 0xFFFF00 / 0x100 = 0xFFFF
        run_div(16'hFFFF, 16'h0100);
        check_result(16'hFFFF, "max / 1.0 = max");

        // Test 20: 4.0 / 3.0 ~ 1.333
        // (0x0400 << 8) / 0x0300 = 0x40000 / 0x300 = 341 = 0x155 (truncated)
        run_div(16'h0400, 16'h0300);
        check_result(16'h0155, "4.0 / 3.0 ~ 1.333 (truncated)");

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
