`timescale 1ns/1ps

module tb_nibble_swap_8;
    reg [7:0] data;
    wire [7:0] result;

    // Instantiate the module under test
    nibble_swap_8 uut (
        .data(data),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing nibble_swap_8...");

        // Test 1: 0x00 -> 0x00 (all zeros)
        data = 8'h00; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=%h result=%h (expected 00)", data, result);
        end

        // Test 2: 0xFF -> 0xFF (all ones)
        data = 8'hFF; #10;
        if (result === 8'hFF) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=%h result=%h (expected ff)", data, result);
        end

        // Test 3: 0xAB -> 0xBA
        data = 8'hAB; #10;
        if (result === 8'hBA) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=%h result=%h (expected ba)", data, result);
        end

        // Test 4: 0xF0 -> 0x0F
        data = 8'hF0; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=%h result=%h (expected 0f)", data, result);
        end

        // Test 5: 0x0F -> 0xF0
        data = 8'h0F; #10;
        if (result === 8'hF0) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=%h result=%h (expected f0)", data, result);
        end

        // Test 6: 0x12 -> 0x21
        data = 8'h12; #10;
        if (result === 8'h21) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=%h result=%h (expected 21)", data, result);
        end

        // Test 7: 0x34 -> 0x43
        data = 8'h34; #10;
        if (result === 8'h43) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=%h result=%h (expected 43)", data, result);
        end

        // Test 8: 0x56 -> 0x65
        data = 8'h56; #10;
        if (result === 8'h65) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=%h result=%h (expected 65)", data, result);
        end

        // Test 9: 0x78 -> 0x87
        data = 8'h78; #10;
        if (result === 8'h87) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=%h result=%h (expected 87)", data, result);
        end

        // Test 10: 0x9A -> 0xA9
        data = 8'h9A; #10;
        if (result === 8'hA9) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=%h result=%h (expected a9)", data, result);
        end

        // Test 11: 0xBC -> 0xCB
        data = 8'hBC; #10;
        if (result === 8'hCB) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=%h result=%h (expected cb)", data, result);
        end

        // Test 12: 0xDE -> 0xED
        data = 8'hDE; #10;
        if (result === 8'hED) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=%h result=%h (expected ed)", data, result);
        end

        // Test 13: 0x80 -> 0x08
        data = 8'h80; #10;
        if (result === 8'h08) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=%h result=%h (expected 08)", data, result);
        end

        // Test 14: 0x01 -> 0x10
        data = 8'h01; #10;
        if (result === 8'h10) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=%h result=%h (expected 10)", data, result);
        end

        // Test 15: 0xA5 -> 0x5A (alternating pattern)
        data = 8'hA5; #10;
        if (result === 8'h5A) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=%h result=%h (expected 5a)", data, result);
        end

        // Test 16: 0x3C -> 0xC3
        data = 8'h3C; #10;
        if (result === 8'hC3) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: data=%h result=%h", data, result);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=%h result=%h (expected c3)", data, result);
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
