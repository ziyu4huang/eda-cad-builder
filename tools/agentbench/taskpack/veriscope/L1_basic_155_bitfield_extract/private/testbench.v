`timescale 1ns/1ps

module tb_bitfield_extract;
    reg [7:0] data;
    reg [2:0] start;
    reg [2:0] width_m1;
    wire [7:0] result;

    // Instantiate the module under test
    bitfield_extract uut (
        .data(data),
        .start(start),
        .width_m1(width_m1),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bitfield_extract...");

        // Test 1: data=0xFF, start=0, width_m1=7 -> extract all 8 bits -> 0xFF
        data = 8'hFF; start = 3'd0; width_m1 = 3'd7; #10;
        if (result === 8'hFF) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=%h start=%0d wm1=%0d result=%h (expected ff)", data, start, width_m1, result);
        end

        // Test 2: data=0xFF, start=2, width_m1=2 -> extract 3 bits at pos 2 -> 0x07
        data = 8'hFF; start = 3'd2; width_m1 = 3'd2; #10;
        if (result === 8'h07) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=%h start=%0d wm1=%0d result=%h (expected 07)", data, start, width_m1, result);
        end

        // Test 3: data=0xA5, start=0, width_m1=3 -> lower nibble -> 0x05
        data = 8'hA5; start = 3'd0; width_m1 = 3'd3; #10;
        if (result === 8'h05) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=%h start=%0d wm1=%0d result=%h (expected 05)", data, start, width_m1, result);
        end

        // Test 4: data=0xA5, start=4, width_m1=3 -> upper nibble -> 0x0A
        data = 8'hA5; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'h0A) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=%h start=%0d wm1=%0d result=%h (expected 0a)", data, start, width_m1, result);
        end

        // Test 5: data=0xC3, start=1, width_m1=0 -> 1 bit at pos 1 -> 0x01
        data = 8'hC3; start = 3'd1; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 6: data=0xC3, start=0, width_m1=0 -> 1 bit at pos 0 -> 0x01
        data = 8'hC3; start = 3'd0; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 7: data=0xC3, start=2, width_m1=0 -> 1 bit at pos 2 -> 0x00
        data = 8'hC3; start = 3'd2; width_m1 = 3'd0; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=%h start=%0d wm1=%0d result=%h (expected 00)", data, start, width_m1, result);
        end

        // Test 8: data=0x00, start=0, width_m1=7 -> all zeros -> 0x00
        data = 8'h00; start = 3'd0; width_m1 = 3'd7; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=%h start=%0d wm1=%0d result=%h (expected 00)", data, start, width_m1, result);
        end

        // Test 9: data=0x00, start=3, width_m1=2 -> zeros -> 0x00
        data = 8'h00; start = 3'd3; width_m1 = 3'd2; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=%h start=%0d wm1=%0d result=%h (expected 00)", data, start, width_m1, result);
        end

        // Test 10: data=0xFF, start=0, width_m1=0 -> single LSB -> 0x01
        data = 8'hFF; start = 3'd0; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 11: data=0xFF, start=7, width_m1=0 -> single MSB -> 0x01
        data = 8'hFF; start = 3'd7; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 12: data=0x80, start=7, width_m1=0 -> MSB of 0x80 -> 0x01
        data = 8'h80; start = 3'd7; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 13: data=0x80, start=6, width_m1=0 -> bit 6 of 0x80 -> 0x00
        data = 8'h80; start = 3'd6; width_m1 = 3'd0; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=%h start=%0d wm1=%0d result=%h (expected 00)", data, start, width_m1, result);
        end

        // Test 14: data=0x3C, start=2, width_m1=3 -> 4 bits at pos 2 -> 0x0F
        data = 8'h3C; start = 3'd2; width_m1 = 3'd3; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=%h start=%0d wm1=%0d result=%h (expected 0f)", data, start, width_m1, result);
        end

        // Test 15: data=0xAA, start=1, width_m1=1 -> 2 bits at pos 1 -> 0x01
        data = 8'hAA; start = 3'd1; width_m1 = 3'd1; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 16: data=0x55, start=0, width_m1=1 -> 2 bits at pos 0 -> 0x01
        data = 8'h55; start = 3'd0; width_m1 = 3'd1; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=%h start=%0d wm1=%0d result=%h (expected 01)", data, start, width_m1, result);
        end

        // Test 17: data=0xDB, start=3, width_m1=2 -> 3 bits at pos 3 -> 0x03
        data = 8'hDB; start = 3'd3; width_m1 = 3'd2; #10;
        if (result === 8'h03) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 17: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=%h start=%0d wm1=%0d result=%h (expected 03)", data, start, width_m1, result);
        end

        // Test 18: data=0xF0, start=4, width_m1=3 -> upper nibble of 0xF0 -> 0x0F
        data = 8'hF0; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 18: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=%h start=%0d wm1=%0d result=%h (expected 0f)", data, start, width_m1, result);
        end

        // Test 19: data=0x0F, start=4, width_m1=3 -> upper nibble of 0x0F -> 0x00
        data = 8'h0F; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 19: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=%h start=%0d wm1=%0d result=%h (expected 00)", data, start, width_m1, result);
        end

        // Test 20: data=0xE7, start=0, width_m1=2 -> lower 3 bits of 0xE7 -> 0x07
        data = 8'hE7; start = 3'd0; width_m1 = 3'd2; #10;
        if (result === 8'h07) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 20: data=%h start=%0d wm1=%0d result=%h", data, start, width_m1, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=%h start=%0d wm1=%0d result=%h (expected 07)", data, start, width_m1, result);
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
