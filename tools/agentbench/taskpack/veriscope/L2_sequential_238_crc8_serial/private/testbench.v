`timescale 1ns/1ps

module tb_crc8_serial;

    reg clk, rst, data_in, data_valid, init;
    wire [7:0] crc;

    crc8_serial uut(.clk(clk), .rst(rst), .data_in(data_in),
                     .data_valid(data_valid), .init(init), .crc(crc));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_crc;
        input [255:0] msg;
        begin
            if (crc === exp_crc) begin
                $display("[PASS] %0s: crc=0x%02h", msg, crc);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: crc=0x%02h (exp 0x%02h)", msg, crc, exp_crc);
                fail_count = fail_count + 1;
            end
        end
    endtask

    // Task to feed one bit
    task feed_bit;
        input bit_val;
        begin
            data_in = bit_val;
            data_valid = 1;
            @(posedge clk); #1;
            data_valid = 0;
        end
    endtask

    // Task to feed a full byte MSB first
    task feed_byte;
        input [7:0] byte_val;
        integer i;
        begin
            for (i = 7; i >= 0; i = i - 1) begin
                feed_bit(byte_val[i]);
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 0; data_valid = 0; init = 0;
        #20;
        rst = 0;
        #1;
        check(8'hFF, "after reset: crc=0xFF");

        // ====== Test 1: Feed byte 0x00, expect CRC=0xF3 ======
        feed_byte(8'h00);
        check(8'hF3, "CRC after byte 0x00");

        // ====== Test 2: Init and feed byte 0xFF, expect CRC=0x00 ======
        init = 1;
        @(posedge clk); #1;
        init = 0;
        check(8'hFF, "after init: crc=0xFF");

        feed_byte(8'hFF);
        check(8'h00, "CRC after byte 0xFF");

        // ====== Test 3: Init and feed byte 0xA5, expect CRC=0x81 ======
        init = 1;
        @(posedge clk); #1;
        init = 0;

        feed_byte(8'hA5);
        check(8'h81, "CRC after byte 0xA5");

        // ====== Test 4: Init and feed two bytes 0x31, 0x32 ======
        init = 1;
        @(posedge clk); #1;
        init = 0;

        feed_byte(8'h31);
        check(8'h64, "CRC after byte 0x31");

        feed_byte(8'h32);
        check(8'hA5, "CRC after bytes 0x31,0x32");

        // ====== Test 5: CRC holds when data_valid=0 ======
        @(posedge clk); #1;
        check(8'hA5, "CRC holds when idle (cycle 1)");

        @(posedge clk); #1;
        check(8'hA5, "CRC holds when idle (cycle 2)");

        // ====== Test 6: Full reset clears CRC ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check(8'hFF, "full reset: crc=0xFF");

        // ====== Test 7: Partial byte then init restarts CRC ======
        feed_bit(1);
        feed_bit(0);
        feed_bit(1);
        // CRC is now some intermediate value, init should reset it
        init = 1;
        @(posedge clk); #1;
        init = 0;
        check(8'hFF, "init after partial byte: crc=0xFF");

        // Continue with fresh byte
        feed_byte(8'h00);
        check(8'hF3, "CRC after fresh 0x00 post-init");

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
