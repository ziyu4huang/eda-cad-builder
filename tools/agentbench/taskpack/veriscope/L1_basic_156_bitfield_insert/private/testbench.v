`timescale 1ns/1ps

module tb_bitfield_insert;
    reg [7:0] original;
    reg [7:0] insert_val;
    reg [2:0] start;
    reg [2:0] width_m1;
    wire [7:0] result;

    // Instantiate the module under test
    bitfield_insert uut (
        .original(original),
        .insert_val(insert_val),
        .start(start),
        .width_m1(width_m1),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bitfield_insert...");

        // Test 1: Clear bits [4:2] of 0xFF -> 0xE3
        original = 8'hFF; insert_val = 8'h00; start = 3'd2; width_m1 = 3'd2; #10;
        if (result === 8'hE3) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: original=0xFF, insert_val=0x00, start=2, width_m1=2, expected 0xE3, got 0x%02h", result);
        end

        // Test 2: Insert all 8 bits of 0xFF into 0x00 -> 0xFF
        original = 8'h00; insert_val = 8'hFF; start = 3'd0; width_m1 = 3'd7; #10;
        if (result === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: original=0x00, insert_val=0xFF, start=0, width_m1=7, expected 0xFF, got 0x%02h", result);
        end

        // Test 3: Insert 0x0F at bit 4 into 0x00 -> 0xF0
        original = 8'h00; insert_val = 8'h0F; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: original=0x00, insert_val=0x0F, start=4, width_m1=3, expected 0xF0, got 0x%02h", result);
        end

        // Test 4: Insert 3 bits (101) at bit 1 into 0xAA -> 0xAA
        original = 8'hAA; insert_val = 8'h05; start = 3'd1; width_m1 = 3'd2; #10;
        if (result === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: original=0xAA, insert_val=0x05, start=1, width_m1=2, expected 0xAA, got 0x%02h", result);
        end

        // Test 5: Clear single bit 0 of 0xFF -> 0xFE
        original = 8'hFF; insert_val = 8'h00; start = 3'd0; width_m1 = 3'd0; #10;
        if (result === 8'hFE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: original=0xFF, insert_val=0x00, start=0, width_m1=0, expected 0xFE, got 0x%02h", result);
        end

        // Test 6: Set single bit 7 of 0x00 -> 0x80
        original = 8'h00; insert_val = 8'h01; start = 3'd7; width_m1 = 3'd0; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: original=0x00, insert_val=0x01, start=7, width_m1=0, expected 0x80, got 0x%02h", result);
        end

        // Test 7: Clear all 8 bits of 0xFF -> 0x00
        original = 8'hFF; insert_val = 8'h00; start = 3'd0; width_m1 = 3'd7; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: original=0xFF, insert_val=0x00, start=0, width_m1=7, expected 0x00, got 0x%02h", result);
        end

        // Test 8: Set bit 0 only of 0x00 -> 0x01
        original = 8'h00; insert_val = 8'hFF; start = 3'd0; width_m1 = 3'd0; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: original=0x00, insert_val=0xFF, start=0, width_m1=0, expected 0x01, got 0x%02h", result);
        end

        // Test 9: Replace all bits of 0xAA with 0x55 -> 0x55
        original = 8'hAA; insert_val = 8'h55; start = 3'd0; width_m1 = 3'd7; #10;
        if (result === 8'h55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: original=0xAA, insert_val=0x55, start=0, width_m1=7, expected 0x55, got 0x%02h", result);
        end

        // Test 10: Insert 0x0A at bit 4 into 0x0F -> 0xAF
        original = 8'h0F; insert_val = 8'h0A; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'hAF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: original=0x0F, insert_val=0x0A, start=4, width_m1=3, expected 0xAF, got 0x%02h", result);
        end

        // Test 11: Insert 0x05 at bit 0 into 0xF0 -> 0xF5
        original = 8'hF0; insert_val = 8'h05; start = 3'd0; width_m1 = 3'd3; #10;
        if (result === 8'hF5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: original=0xF0, insert_val=0x05, start=0, width_m1=3, expected 0xF5, got 0x%02h", result);
        end

        // Test 12: Insert 2 bits (11) at bit 2 into 0xCC -> 0xCC
        original = 8'hCC; insert_val = 8'h03; start = 3'd2; width_m1 = 3'd1; #10;
        if (result === 8'hCC) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: original=0xCC, insert_val=0x03, start=2, width_m1=1, expected 0xCC, got 0x%02h", result);
        end

        // Test 13: Clear upper nibble of 0xFF -> 0x0F
        original = 8'hFF; insert_val = 8'h00; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: original=0xFF, insert_val=0x00, start=4, width_m1=3, expected 0x0F, got 0x%02h", result);
        end

        // Test 14: Set upper nibble of 0x00 -> 0xF0
        original = 8'h00; insert_val = 8'hFF; start = 3'd4; width_m1 = 3'd3; #10;
        if (result === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: original=0x00, insert_val=0xFF, start=4, width_m1=3, expected 0xF0, got 0x%02h", result);
        end

        // Test 15: Insert 0xF into lower nibble of 0x12 -> 0x1F
        original = 8'h12; insert_val = 8'h0F; start = 3'd0; width_m1 = 3'd3; #10;
        if (result === 8'h1F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: original=0x12, insert_val=0x0F, start=0, width_m1=3, expected 0x1F, got 0x%02h", result);
        end

        // Test 16: Insert 7 bits of 0x7F into lower 7 bits of 0x80 -> 0xFF
        original = 8'h80; insert_val = 8'h7F; start = 3'd0; width_m1 = 3'd6; #10;
        if (result === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: original=0x80, insert_val=0x7F, start=0, width_m1=6, expected 0xFF, got 0x%02h", result);
        end

        // Test 17: Insert 4 bits of 0xAA (1010) at bit 1 into 0xFF -> 0xF5
        original = 8'hFF; insert_val = 8'hAA; start = 3'd1; width_m1 = 3'd3; #10;
        if (result === 8'hF5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: original=0xFF, insert_val=0xAA, start=1, width_m1=3, expected 0xF5, got 0x%02h", result);
        end

        // Test 18: Insert 2 bits (11) at bit 6 into 0x55 -> 0xD5
        original = 8'h55; insert_val = 8'h03; start = 3'd6; width_m1 = 3'd1; #10;
        if (result === 8'hD5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: original=0x55, insert_val=0x03, start=6, width_m1=1, expected 0xD5, got 0x%02h", result);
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
