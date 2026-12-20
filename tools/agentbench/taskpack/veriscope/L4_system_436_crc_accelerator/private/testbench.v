`timescale 1ns/1ps

module tb_crc_accel;

    reg clk, rst;
    reg [31:0] cfg_poly;
    reg [1:0] cfg_width;
    reg [7:0] data_in;
    reg data_valid;
    reg init;
    wire [31:0] crc_out;

    crc_accel uut (
        .clk(clk), .rst(rst),
        .cfg_poly(cfg_poly),
        .cfg_width(cfg_width),
        .data_in(data_in),
        .data_valid(data_valid),
        .init(init),
        .crc_out(crc_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_crc;
        input [31:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (crc_out !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h, exp %h", test_num, desc, crc_out, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task send_byte;
        input [7:0] b;
        begin
            data_in = b;
            data_valid = 1;
            @(posedge clk); #1;
            data_valid = 0;
        end
    endtask

    // CRC-8 with poly 0x07 reference values computed manually:
    // For single byte 0x00: CRC = 0x00
    // For single byte 0x01: process bits 0,0,0,0,0,0,0,1
    //   bit7(0): xor=0^0=0, shift, no xor -> crc=0x00
    //   bit6(0): xor=0^0=0 -> 0x00
    //   bit5(0): -> 0x00
    //   bit4(0): -> 0x00
    //   bit3(0): -> 0x00
    //   bit2(0): -> 0x00
    //   bit1(0): -> 0x00
    //   bit0(1): xor=0^1=1, shift -> 0x00, xor poly -> 0x07
    //   CRC-8(0x01) = 0x07

    initial begin
        $display("Testing CRC Hardware Accelerator...");

        rst = 1; cfg_poly = 32'h0; cfg_width = 2'b00; data_in = 8'h0; data_valid = 0; init = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: CRC-8 with poly 0x07, single byte 0x00
        cfg_poly = 32'h00000007;
        cfg_width = 2'b00;
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h00);
        check_crc(32'h00000000, "CRC8 byte 0x00");

        // Test 2: CRC-8, byte 0x01 -> 0x07
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h01);
        check_crc(32'h00000007, "CRC8 byte 0x01");

        // Test 3: CRC-8, byte 0x02 -> 0x0E
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h02);
        check_crc(32'h0000000E, "CRC8 byte 0x02");

        // Test 4: CRC-8, two bytes: 0x01 then 0x00
        // After 0x01: crc=0x07
        // Process 0x00 with initial crc=0x07 (=0000_0111):
        //   bit7(0): xor=0^0=0, shift -> 0x0E, no xor -> 0x0E
        //   bit6(0): xor=0^0=0, shift -> 0x1C
        //   bit5(0): xor=0^0=0, shift -> 0x38
        //   bit4(0): xor=0^0=0, shift -> 0x70
        //   bit3(0): xor=0^0=0, shift -> 0xE0
        //   bit2(0): xor=1^0=1, shift -> 0xC0, xor 0x07 -> 0xC7
        //   bit1(0): xor=1^0=1, shift -> 0x8E, xor 0x07 -> 0x89
        //   bit0(0): xor=1^0=1, shift -> 0x12, xor 0x07 -> 0x15
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h01);
        send_byte(8'h00);
        check_crc(32'h00000015, "CRC8 bytes 01,00");

        // Test 5: CRC-16 with poly 0x1021 (CCITT), byte 0x01
        // CRC starts at 0, process 0x01 MSB first
        // bit7-1(0): xor=0, shift, no change -> crc stays 0
        // bit0(1): xor=0^1=1, shift -> 0x0000, xor 0x1021 -> 0x1021
        cfg_poly = 32'h00001021;
        cfg_width = 2'b01;
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h01);
        check_crc(32'h00001021, "CRC16 byte 0x01");

        // Test 6: CRC-16, byte 0x31 ('1')
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h31);
        // 0x31 = 0011_0001
        // Starting from crc=0:
        // bit7(0): xor=0, shift->0x0000
        // bit6(0): xor=0, shift->0x0000
        // bit5(1): xor=0^1=1, shift->0x0000, xor poly->0x1021
        // bit4(1): xor=0^1=1, shift->0x2042, xor poly->0x3063
        // bit3(0): xor=0^0=0, shift->0x60C6
        // bit2(0): xor=0^0=0, shift->0xC18C
        // bit1(0): xor=1^0=1, shift->0x8318, xor poly->0x9339
        // bit0(1): xor=1^1=0, shift->0x2672
        check_crc(32'h00002672, "CRC16 byte 0x31");

        // Test 7: Init clears CRC
        send_byte(8'hFF); // Some data
        init = 1;
        @(posedge clk); #1;
        init = 0;
        @(posedge clk); #1;
        check_crc(32'h00000000, "Init clears CRC");

        // Test 8: CRC-32 with poly 0x04C11DB7, byte 0x01
        cfg_poly = 32'h04C11DB7;
        cfg_width = 2'b10;
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h01);
        // bit7-1(0): crc stays 0
        // bit0(1): xor=0^1=1, shift->0, xor poly->0x04C11DB7
        check_crc(32'h04C11DB7, "CRC32 byte 0x01");

        // Test 9: CRC-32, byte 0x00 then 0x00 (two zero bytes)
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h00);
        check_crc(32'h00000000, "CRC32 byte 0x00");
        send_byte(8'h00);
        check_crc(32'h00000000, "CRC32 two zero bytes");

        // Test 10: Reset clears everything
        send_byte(8'hAA);
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check_crc(32'h00000000, "Reset clears CRC");

        // Test 11: data_valid not asserted, CRC doesn't change
        cfg_poly = 32'h00000007;
        cfg_width = 2'b00;
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h01); // crc = 0x07
        data_in = 8'hFF;
        data_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_crc(32'h00000007, "CRC holds when not valid");

        // Test 12: CRC-8, sequence of 3 bytes
        init = 1;
        @(posedge clk); #1;
        init = 0;
        send_byte(8'h31); // '1'
        send_byte(8'h32); // '2'
        send_byte(8'h33); // '3'
        // Manually: CRC8(0x07) for "123"
        // After 0x31: process 0011_0001 with crc=0
        //   bit7(0):0, bit6(0):0, bit5(1): xor=1, shift->0, xor 07->07
        //   bit4(1): xor=0^1=1, shift->0E, xor 07->09
        //   bit3(0): xor=0, shift->12
        //   bit2(0): xor=0, shift->24
        //   bit1(0): xor=0, shift->48
        //   bit0(1): xor=0^1=1, shift->90, xor 07->97
        // After 0x31: crc=0x97
        // After 0x32 (0011_0010) with crc=0x97=1001_0111:
        //   bit7(0): xor=1^0=1, shift->2E, xor 07->29
        //   bit6(0): xor=0^0=0, shift->52
        //   bit5(1): xor=0^1=1, shift->A4, xor 07->A3
        //   bit4(1): xor=1^1=0, shift->46
        //   bit3(0): xor=0^0=0, shift->8C
        //   bit2(0): xor=1^0=1, shift->18, xor 07->1F
        //   bit1(1): xor=0^1=1, shift->3E, xor 07->39
        //   bit0(0): xor=0^0=0, shift->72
        // After 0x32: crc=0x72
        // After 0x33 (0011_0011) with crc=0x72=0111_0010:
        //   bit7(0): xor=0^0=0, shift->E4
        //   bit6(0): xor=1^0=1, shift->C8, xor 07->CF
        //   bit5(1): xor=1^1=0, shift->9E
        //   bit4(1): xor=1^1=0, shift->3C
        //   bit3(0): xor=0^0=0, shift->78
        //   bit2(0): xor=0^0=0, shift->F0
        //   bit1(1): xor=1^1=0, shift->E0
        //   bit0(1): xor=1^1=0, shift->C0
        // After 0x33: crc=0xC0
        check_crc(32'h000000C0, "CRC8 string 123");

        @(posedge clk); #1;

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
