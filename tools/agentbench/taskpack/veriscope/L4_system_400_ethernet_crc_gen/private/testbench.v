`timescale 1ns/1ps

module tb_eth_crc32;

    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg data_valid;
    reg is_last;
    wire [31:0] crc_out;
    wire crc_valid;
    wire crc_error;

    eth_crc32 uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .is_last(is_last),
        .crc_out(crc_out),
        .crc_valid(crc_valid),
        .crc_error(crc_error)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    task send_byte;
        input [7:0] d;
        input last;
        begin
            data_in = d;
            data_valid = 1'b1;
            is_last = last;
            @(posedge clk);
            #1;
        end
    endtask

    task idle;
        begin
            data_valid = 1'b0;
            is_last = 1'b0;
            data_in = 8'd0;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing Ethernet CRC-32 Generator/Checker...");

        // Initialize
        rst = 1; data_in = 0; data_valid = 0; is_last = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({32'd0, crc_out}, {32'd0, 32'd0}, "Reset: crc_out=0");
        check({63'd0, crc_valid}, {63'd0, 1'b0}, "Reset: crc_valid=0");
        check({63'd0, crc_error}, {63'd0, 1'b0}, "Reset: crc_error=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: CRC of single byte 0x00 ===
        // Known CRC-32 of [0x00] = 0xD202EF8D
        send_byte(8'h00, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "Single 0x00: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hD202EF8D}, "Single 0x00: crc=0xD202EF8D");

        idle;
        check({63'd0, crc_valid}, {63'd0, 1'b0}, "After output: crc_valid=0");

        // === Test 2: CRC of "123456789" (standard test vector) ===
        // ASCII: 0x31 0x32 0x33 0x34 0x35 0x36 0x37 0x38 0x39
        // Known CRC-32 = 0xCBF43926
        send_byte(8'h31, 1'b0);
        send_byte(8'h32, 1'b0);
        send_byte(8'h33, 1'b0);
        send_byte(8'h34, 1'b0);
        send_byte(8'h35, 1'b0);
        send_byte(8'h36, 1'b0);
        send_byte(8'h37, 1'b0);
        send_byte(8'h38, 1'b0);
        send_byte(8'h39, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "123456789: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hCBF43926}, "123456789: crc=0xCBF43926");

        idle;

        // === Test 3: CRC check mode - append CRC bytes and verify residual ===
        // Send "123456789" + its CRC (0xCBF43926) in little-endian byte order
        // CRC bytes: 0x26, 0x39, 0xF4, 0xCB
        // The residual should be 0x2144DF1C, so crc_error should be 0
        send_byte(8'h31, 1'b0);
        send_byte(8'h32, 1'b0);
        send_byte(8'h33, 1'b0);
        send_byte(8'h34, 1'b0);
        send_byte(8'h35, 1'b0);
        send_byte(8'h36, 1'b0);
        send_byte(8'h37, 1'b0);
        send_byte(8'h38, 1'b0);
        send_byte(8'h39, 1'b0);
        // Append CRC in little-endian
        send_byte(8'h26, 1'b0);
        send_byte(8'h39, 1'b0);
        send_byte(8'hF4, 1'b0);
        send_byte(8'hCB, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "Check mode: crc_valid=1");
        check({63'd0, crc_error}, {63'd0, 1'b0}, "Check mode: crc_error=0 (valid)");

        idle;

        // === Test 4: CRC check with corrupted data - should flag error ===
        send_byte(8'h31, 1'b0);
        send_byte(8'h32, 1'b0);
        send_byte(8'h33, 1'b0);
        send_byte(8'h34, 1'b0);
        send_byte(8'h35, 1'b0);
        send_byte(8'h36, 1'b0);
        send_byte(8'h37, 1'b0);
        send_byte(8'h38, 1'b0);
        send_byte(8'h39, 1'b0);
        // Append WRONG CRC
        send_byte(8'h00, 1'b0);
        send_byte(8'h00, 1'b0);
        send_byte(8'h00, 1'b0);
        send_byte(8'h00, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "Corrupt check: crc_valid=1");
        check({63'd0, crc_error}, {63'd0, 1'b1}, "Corrupt check: crc_error=1");

        idle;

        // === Test 5: Back-to-back frames ===
        // Frame 1: single byte 0xFF
        // Known CRC-32 of [0xFF] = 0xFF000000
        send_byte(8'hFF, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "B2B frame1: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hFF000000}, "B2B frame1: crc=0xFF000000");

        // Frame 2 immediately: single byte 0x00
        send_byte(8'h00, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "B2B frame2: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hD202EF8D}, "B2B frame2: crc=0xD202EF8D");

        idle;

        // === Test 6: CRC of two bytes [0x01, 0x02] ===
        // Known CRC-32 of [0x01, 0x02] = 0xB6CC4292
        send_byte(8'h01, 1'b0);
        send_byte(8'h02, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "0x0102: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hB6CC4292}, "0x0102: crc=0xB6CC4292");

        idle;

        // === Test 7: Gap in data stream (valid deasserted mid-frame) ===
        send_byte(8'h31, 1'b0);
        send_byte(8'h32, 1'b0);
        idle;
        idle;
        send_byte(8'h33, 1'b0);
        send_byte(8'h34, 1'b0);
        send_byte(8'h35, 1'b0);
        send_byte(8'h36, 1'b0);
        send_byte(8'h37, 1'b0);
        send_byte(8'h38, 1'b0);
        send_byte(8'h39, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "Gap: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hCBF43926}, "Gap: same CRC as 123456789");

        idle;

        // === Test 8: Reset mid-frame ===
        send_byte(8'hAA, 1'b0);
        send_byte(8'hBB, 1'b0);
        rst = 1;
        @(posedge clk);
        #1;
        check({63'd0, crc_valid}, {63'd0, 1'b0}, "Mid-reset: crc_valid=0");
        rst = 0;
        @(posedge clk);
        #1;

        // After reset, new frame should work correctly
        send_byte(8'h00, 1'b1);
        check({63'd0, crc_valid}, {63'd0, 1'b1}, "Post-reset: crc_valid=1");
        check({32'd0, crc_out}, {32'd0, 32'hD202EF8D}, "Post-reset: crc correct");

        idle;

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
