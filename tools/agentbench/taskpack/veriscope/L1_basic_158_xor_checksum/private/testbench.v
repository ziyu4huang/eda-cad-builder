`timescale 1ns/1ps

module tb_xor_checksum;
    reg [7:0] byte0;
    reg [7:0] byte1;
    reg [7:0] byte2;
    reg [7:0] byte3;
    wire [7:0] checksum;

    // Instantiate the module under test
    xor_checksum uut (
        .byte0(byte0),
        .byte1(byte1),
        .byte2(byte2),
        .byte3(byte3),
        .checksum(checksum)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing xor_checksum...");

        // Test 1: All zeros -> 0x00
        byte0 = 8'h00; byte1 = 8'h00; byte2 = 8'h00; byte3 = 8'h00; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: 0x00^0x00^0x00^0x00, expected 0x00, got 0x%02h", checksum);
        end

        // Test 2: All 0xFF -> 0x00 (even parity cancels)
        byte0 = 8'hFF; byte1 = 8'hFF; byte2 = 8'hFF; byte3 = 8'hFF; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: 0xFF^0xFF^0xFF^0xFF, expected 0x00, got 0x%02h", checksum);
        end

        // Test 3: Only byte0 non-zero -> 0xAA
        byte0 = 8'hAA; byte1 = 8'h00; byte2 = 8'h00; byte3 = 8'h00; #10;
        if (checksum === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: 0xAA^0x00^0x00^0x00, expected 0xAA, got 0x%02h", checksum);
        end

        // Test 4: Only byte1 non-zero -> 0x55
        byte0 = 8'h00; byte1 = 8'h55; byte2 = 8'h00; byte3 = 8'h00; #10;
        if (checksum === 8'h55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: 0x00^0x55^0x00^0x00, expected 0x55, got 0x%02h", checksum);
        end

        // Test 5: Only byte2 non-zero -> 0xCC
        byte0 = 8'h00; byte1 = 8'h00; byte2 = 8'hCC; byte3 = 8'h00; #10;
        if (checksum === 8'hCC) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: 0x00^0x00^0xCC^0x00, expected 0xCC, got 0x%02h", checksum);
        end

        // Test 6: Only byte3 non-zero -> 0x33
        byte0 = 8'h00; byte1 = 8'h00; byte2 = 8'h00; byte3 = 8'h33; #10;
        if (checksum === 8'h33) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: 0x00^0x00^0x00^0x33, expected 0x33, got 0x%02h", checksum);
        end

        // Test 7: FF^FF pair cancels -> 0x00
        byte0 = 8'hFF; byte1 = 8'hFF; byte2 = 8'h00; byte3 = 8'h00; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: 0xFF^0xFF^0x00^0x00, expected 0x00, got 0x%02h", checksum);
        end

        // Test 8: Complementary pair AA^55 = FF
        byte0 = 8'hAA; byte1 = 8'h55; byte2 = 8'h00; byte3 = 8'h00; #10;
        if (checksum === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: 0xAA^0x55^0x00^0x00, expected 0xFF, got 0x%02h", checksum);
        end

        // Test 9: Ascending pattern -> 0x08
        byte0 = 8'h12; byte1 = 8'h34; byte2 = 8'h56; byte3 = 8'h78; #10;
        if (checksum === 8'h08) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: 0x12^0x34^0x56^0x78, expected 0x08, got 0x%02h", checksum);
        end

        // Test 10: Powers of 2 -> 0x0F
        byte0 = 8'h01; byte1 = 8'h02; byte2 = 8'h04; byte3 = 8'h08; #10;
        if (checksum === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: 0x01^0x02^0x04^0x08, expected 0x0F, got 0x%02h", checksum);
        end

        // Test 11: Upper powers of 2 -> 0xF0
        byte0 = 8'h80; byte1 = 8'h40; byte2 = 8'h20; byte3 = 8'h10; #10;
        if (checksum === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: 0x80^0x40^0x20^0x10, expected 0xF0, got 0x%02h", checksum);
        end

        // Test 12: Alternating FF/00 -> 0x00
        byte0 = 8'hFF; byte1 = 8'h00; byte2 = 8'hFF; byte3 = 8'h00; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: 0xFF^0x00^0xFF^0x00, expected 0x00, got 0x%02h", checksum);
        end

        // Test 13: Alternating 00/FF -> 0x00
        byte0 = 8'h00; byte1 = 8'hFF; byte2 = 8'h00; byte3 = 8'hFF; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: 0x00^0xFF^0x00^0xFF, expected 0x00, got 0x%02h", checksum);
        end

        // Test 14: DEADBEEF pattern -> 0x22
        byte0 = 8'hDE; byte1 = 8'hAD; byte2 = 8'hBE; byte3 = 8'hEF; #10;
        if (checksum === 8'h22) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: 0xDE^0xAD^0xBE^0xEF, expected 0x22, got 0x%02h", checksum);
        end

        // Test 15: Nibble pattern -> 0x00
        byte0 = 8'h0F; byte1 = 8'hF0; byte2 = 8'h0F; byte3 = 8'hF0; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: 0x0F^0xF0^0x0F^0xF0, expected 0x00, got 0x%02h", checksum);
        end

        // Test 16: Checkerboard pair -> 0x00
        byte0 = 8'hA5; byte1 = 8'h5A; byte2 = 8'hA5; byte3 = 8'h5A; #10;
        if (checksum === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: 0xA5^0x5A^0xA5^0x5A, expected 0x00, got 0x%02h", checksum);
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
