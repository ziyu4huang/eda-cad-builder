`timescale 1ns/1ps

module tb_crc16_parallel;

    reg clk;
    reg rst;
    reg [7:0] data_in;
    reg data_valid;
    reg init;
    wire [15:0] crc;

    crc16_parallel uut (
        .clk(clk),
        .rst(rst),
        .data_in(data_in),
        .data_valid(data_valid),
        .init(init),
        .crc(crc)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_crc;
        input [15:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (crc === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - crc=%h, expected=%h",
                         test_num, test_desc, crc, expected);
            end
        end
    endtask

    task feed_byte;
        input [7:0] byte_val;
        begin
            data_in = byte_val;
            data_valid = 1;
            @(posedge clk);
            #1;
            data_valid = 0;
        end
    endtask

    task do_init;
        begin
            init = 1;
            @(posedge clk);
            #1;
            init = 0;
        end
    endtask

    initial begin
        $display("Testing CRC-16-CCITT Parallel Calculator...");

        // Initialize
        rst = 1; data_in = 0; data_valid = 0; init = 0;
        @(posedge clk); @(posedge clk);
        #1;
        check_crc(16'hFFFF, "Reset value");

        rst = 0;
        @(posedge clk);
        #1;
        check_crc(16'hFFFF, "After reset release");

        // Test 1: Single byte 0x31 ('1')
        do_init;
        feed_byte(8'h31);
        check_crc(16'hC782, "CRC after 0x31");

        // Test 2: Two bytes "12" (0x31, 0x32)
        do_init;
        feed_byte(8'h31);
        check_crc(16'hC782, "CRC after 0x31 (seq)");
        feed_byte(8'h32);
        check_crc(16'h3DBA, "CRC after 0x31,0x32");

        // Test 3: Three bytes "123" (0x31, 0x32, 0x33)
        do_init;
        feed_byte(8'h31);
        feed_byte(8'h32);
        feed_byte(8'h33);
        check_crc(16'h5BCE, "CRC after '123'");

        // Test 4: Standard test "123456789"
        do_init;
        feed_byte(8'h31);  // '1'
        feed_byte(8'h32);  // '2'
        feed_byte(8'h33);  // '3'
        feed_byte(8'h34);  // '4'
        check_crc(16'h5349, "CRC after '1234'");
        feed_byte(8'h35);  // '5'
        feed_byte(8'h36);  // '6'
        feed_byte(8'h37);  // '7'
        feed_byte(8'h38);  // '8'
        check_crc(16'hA12B, "CRC after '12345678'");
        feed_byte(8'h39);  // '9'
        check_crc(16'h29B1, "CRC after '123456789' (standard)");

        // Test 5: Single byte 0x00
        do_init;
        feed_byte(8'h00);
        check_crc(16'hE1F0, "CRC after 0x00");

        // Test 6: Single byte 0xFF
        do_init;
        feed_byte(8'hFF);
        check_crc(16'hFF00, "CRC after 0xFF");

        // Test 7: Two zero bytes
        do_init;
        feed_byte(8'h00);
        feed_byte(8'h00);
        check_crc(16'h1D0F, "CRC after 0x00,0x00");

        // Test 8: Two 0xFF bytes
        do_init;
        feed_byte(8'hFF);
        feed_byte(8'hFF);
        check_crc(16'h0000, "CRC after 0xFF,0xFF");

        // Test 9: 0xAA, 0x55
        do_init;
        feed_byte(8'hAA);
        check_crc(16'hF550, "CRC after 0xAA");
        feed_byte(8'h55);
        check_crc(16'hE5EA, "CRC after 0xAA,0x55");

        // Test 10: "Hello" (0x48, 0x65, 0x6C, 0x6C, 0x6F)
        do_init;
        feed_byte(8'h48);
        check_crc(16'h283C, "CRC after 'H'");
        feed_byte(8'h65);
        check_crc(16'hA569, "CRC after 'He'");
        feed_byte(8'h6C);
        check_crc(16'h2165, "CRC after 'Hel'");
        feed_byte(8'h6C);
        check_crc(16'hFC69, "CRC after 'Hell'");
        feed_byte(8'h6F);
        check_crc(16'hDADA, "CRC after 'Hello'");

        // Test 11: Init during idle (no data_valid)
        do_init;
        check_crc(16'hFFFF, "Init resets to FFFF");

        // Test 12: Init takes priority over data_valid
        data_in = 8'hAA;
        data_valid = 1;
        init = 1;
        @(posedge clk);
        #1;
        data_valid = 0;
        init = 0;
        #1;
        check_crc(16'hFFFF, "Init priority over data_valid");

        // Test 13: No change when data_valid is 0
        do_init;
        data_in = 8'h55;
        data_valid = 0;
        @(posedge clk);
        #1;
        check_crc(16'hFFFF, "No update when data_valid=0");

        // Test 14: Reset overrides everything
        feed_byte(8'hAA);
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        #1;
        check_crc(16'hFFFF, "Reset overrides");

        // Test 15: Back-to-back data valid
        do_init;
        data_in = 8'h31; data_valid = 1;
        @(posedge clk);
        #1;
        check_crc(16'hC782, "Back-to-back byte 1");
        data_in = 8'h32; data_valid = 1;
        @(posedge clk);
        #1;
        check_crc(16'h3DBA, "Back-to-back byte 2");
        data_in = 8'h33; data_valid = 1;
        @(posedge clk);
        #1;
        data_valid = 0;
        #1;
        check_crc(16'h5BCE, "Back-to-back byte 3");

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
