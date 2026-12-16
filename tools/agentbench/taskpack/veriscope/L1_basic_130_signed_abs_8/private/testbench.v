`timescale 1ns/1ps

module tb_signed_abs_8;
    reg [7:0] in_val;
    wire [7:0] out_val;
    wire overflow;

    // Instantiate the module under test
    signed_abs_8 uut (
        .in_val(in_val),
        .out_val(out_val),
        .overflow(overflow)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing signed_abs_8...");

        // Test 1: 0 -> 0, no overflow
        in_val = 8'h00; #10;
        if (out_val === 8'h00 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in_val=0, expected out_val=0x00 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 2: 1 -> 1, no overflow
        in_val = 8'h01; #10;
        if (out_val === 8'h01 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in_val=1, expected out_val=0x01 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 3: 127 -> 127, no overflow
        in_val = 8'h7F; #10;
        if (out_val === 8'h7F && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in_val=127, expected out_val=0x7F overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 4: -1 (0xFF) -> 1, no overflow
        in_val = 8'hFF; #10;
        if (out_val === 8'h01 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in_val=-1(0xFF), expected out_val=0x01 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 5: -127 (0x81) -> 127, no overflow
        in_val = 8'h81; #10;
        if (out_val === 8'h7F && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in_val=-127(0x81), expected out_val=0x7F overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 6: -128 (0x80) -> 0x7F, overflow=1
        in_val = 8'h80; #10;
        if (out_val === 8'h7F && overflow === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in_val=-128(0x80), expected out_val=0x7F overflow=1, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 7: 50 (0x32) -> 50, no overflow
        in_val = 8'h32; #10;
        if (out_val === 8'h32 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in_val=50, expected out_val=0x32 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 8: -50 (0xCE) -> 50 (0x32), no overflow
        in_val = 8'hCE; #10;
        if (out_val === 8'h32 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in_val=-50(0xCE), expected out_val=0x32 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 9: 2 (0x02) -> 2, no overflow
        in_val = 8'h02; #10;
        if (out_val === 8'h02 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: in_val=2, expected out_val=0x02 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 10: -2 (0xFE) -> 2 (0x02), no overflow
        in_val = 8'hFE; #10;
        if (out_val === 8'h02 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: in_val=-2(0xFE), expected out_val=0x02 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 11: 64 (0x40) -> 64, no overflow
        in_val = 8'h40; #10;
        if (out_val === 8'h40 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: in_val=64, expected out_val=0x40 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 12: -64 (0xC0) -> 64 (0x40), no overflow
        in_val = 8'hC0; #10;
        if (out_val === 8'h40 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: in_val=-64(0xC0), expected out_val=0x40 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 13: 100 (0x64) -> 100, no overflow
        in_val = 8'h64; #10;
        if (out_val === 8'h64 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: in_val=100, expected out_val=0x64 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 14: -100 (0x9C) -> 100 (0x64), no overflow
        in_val = 8'h9C; #10;
        if (out_val === 8'h64 && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: in_val=-100(0x9C), expected out_val=0x64 overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 15: 126 (0x7E) -> 126, no overflow
        in_val = 8'h7E; #10;
        if (out_val === 8'h7E && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: in_val=126, expected out_val=0x7E overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 16: -126 (0x82) -> 126 (0x7E), no overflow
        in_val = 8'h82; #10;
        if (out_val === 8'h7E && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: in_val=-126(0x82), expected out_val=0x7E overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 17: 10 (0x0A) -> 10, no overflow
        in_val = 8'h0A; #10;
        if (out_val === 8'h0A && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: in_val=10, expected out_val=0x0A overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
        end

        // Test 18: -10 (0xF6) -> 10 (0x0A), no overflow
        in_val = 8'hF6; #10;
        if (out_val === 8'h0A && overflow === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: in_val=-10(0xF6), expected out_val=0x0A overflow=0, got out_val=0x%02h overflow=%b", out_val, overflow);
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
