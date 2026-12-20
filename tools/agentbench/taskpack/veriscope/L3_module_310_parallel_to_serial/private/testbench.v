`timescale 1ns/1ps

module tb_parallel_to_serial_8;

    reg clk;
    reg rst;
    reg [7:0] parallel_in;
    reg load;
    wire serial_out;
    wire busy;

    parallel_to_serial_8 uut (
        .clk(clk),
        .rst(rst),
        .parallel_in(parallel_in),
        .load(load),
        .serial_out(serial_out),
        .busy(busy)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    always #5 clk = ~clk;

    task check;
        input exp_serial;
        input exp_busy;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (serial_out === exp_serial && busy === exp_busy) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - sout=%b(exp %b) busy=%b(exp %b)",
                         test_num, test_desc, serial_out, exp_serial, busy, exp_busy);
            end
        end
    endtask

    task load_and_check_byte;
        input [7:0] data;
        input [255:0] desc;
        integer k;
        begin
            parallel_in = data;
            load = 1;
            @(posedge clk); #1;
            load = 0;
            // After load cycle, busy goes high and bits shift out
            for (k = 7; k >= 0; k = k - 1) begin
                @(posedge clk); #1;
                check(data[k], (k > 0) ? 1'b1 : 1'b0, desc);
            end
            // After all bits, busy=0, serial_out=0
            @(posedge clk); #1;
            check(1'b0, 1'b0, "idle after byte");
        end
    endtask

    initial begin
        $display("Testing 8-bit Parallel to Serial Converter...");
        clk = 0;
        rst = 0;
        parallel_in = 8'd0;
        load = 0;

        // Test 1: Reset
        rst = 1;
        @(posedge clk); #1;
        check(1'b0, 1'b0, "reset state");
        rst = 0;
        @(posedge clk); #1;

        // Test 2: Send 0xA5 = 10100101
        load_and_check_byte(8'hA5, "byte A5");

        // Test 3: Send 0xFF = 11111111
        load_and_check_byte(8'hFF, "byte FF");

        // Test 4: Send 0x00 = 00000000
        load_and_check_byte(8'h00, "byte 00");

        // Test 5: Send 0x80 = 10000000
        load_and_check_byte(8'h80, "byte 80");

        // Test 6: Send 0x01 = 00000001
        load_and_check_byte(8'h01, "byte 01");

        // Test 7: Load ignored while busy
        parallel_in = 8'hC3;
        load = 1;
        @(posedge clk); #1;
        load = 0;
        // Now busy, try to load another value
        @(posedge clk); #1;
        // Bit 7 of C3 = 1
        check(1'b1, 1'b1, "C3 bit7");
        // Try load while busy
        parallel_in = 8'h55;
        load = 1;
        @(posedge clk); #1;
        load = 0;
        // Should still be shifting C3, bit 6 = 1
        check(1'b1, 1'b1, "C3 bit6 (load ignored)");
        @(posedge clk); #1;
        check(1'b0, 1'b1, "C3 bit5");
        @(posedge clk); #1;
        check(1'b0, 1'b1, "C3 bit4");
        @(posedge clk); #1;
        check(1'b0, 1'b1, "C3 bit3");
        @(posedge clk); #1;
        check(1'b0, 1'b1, "C3 bit2");
        @(posedge clk); #1;
        check(1'b1, 1'b1, "C3 bit1");
        @(posedge clk); #1;
        check(1'b1, 1'b0, "C3 bit0");
        @(posedge clk); #1;
        check(1'b0, 1'b0, "idle after C3");

        // Test 8: Verify we can load again after completing
        load_and_check_byte(8'h5A, "byte 5A after C3");

        // Test 9: Reset while busy
        parallel_in = 8'hDE;
        load = 1;
        @(posedge clk); #1;
        load = 0;
        @(posedge clk); #1; // shifting bit 7
        @(posedge clk); #1; // shifting bit 6
        rst = 1;
        @(posedge clk); #1;
        check(1'b0, 1'b0, "reset while busy");
        rst = 0;
        @(posedge clk); #1;

        // After reset, can load new byte
        load_and_check_byte(8'h42, "byte 42 after mid-reset");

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
