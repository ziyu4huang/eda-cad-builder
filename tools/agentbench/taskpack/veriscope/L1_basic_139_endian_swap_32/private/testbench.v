`timescale 1ns/1ps

module tb_endian_swap_32;
    reg [31:0] in_val;
    wire [31:0] out_val;

    // Instantiate the module under test
    endian_swap_32 uut (
        .in_val(in_val),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing endian_swap_32...");

        // Test 1: 0x01020304 -> 0x04030201
        in_val = 32'h01020304; #10;
        if (out_val === 32'h04030201) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in=%h out=%h (expected 04030201)", in_val, out_val);
        end

        // Test 2: 0xDEADBEEF -> 0xEFBEADDE
        in_val = 32'hDEADBEEF; #10;
        if (out_val === 32'hEFBEADDE) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in=%h out=%h (expected EFBEADDE)", in_val, out_val);
        end

        // Test 3: All zeros
        in_val = 32'h00000000; #10;
        if (out_val === 32'h00000000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in=%h out=%h (expected 00000000)", in_val, out_val);
        end

        // Test 4: All ones
        in_val = 32'hFFFFFFFF; #10;
        if (out_val === 32'hFFFFFFFF) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in=%h out=%h (expected FFFFFFFF)", in_val, out_val);
        end

        // Test 5: 0xFF000000 -> 0x000000FF
        in_val = 32'hFF000000; #10;
        if (out_val === 32'h000000FF) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in=%h out=%h (expected 000000FF)", in_val, out_val);
        end

        // Test 6: 0x12345678 -> 0x78563412
        in_val = 32'h12345678; #10;
        if (out_val === 32'h78563412) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in=%h out=%h (expected 78563412)", in_val, out_val);
        end

        // Test 7: 0x000000FF -> 0xFF000000
        in_val = 32'h000000FF; #10;
        if (out_val === 32'hFF000000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in=%h out=%h (expected FF000000)", in_val, out_val);
        end

        // Test 8: 0x0000FF00 -> 0x00FF0000
        in_val = 32'h0000FF00; #10;
        if (out_val === 32'h00FF0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in=%h out=%h (expected 00FF0000)", in_val, out_val);
        end

        // Test 9: 0x00FF0000 -> 0x0000FF00
        in_val = 32'h00FF0000; #10;
        if (out_val === 32'h0000FF00) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: in=%h out=%h (expected 0000FF00)", in_val, out_val);
        end

        // Test 10: 0xAABBCCDD -> 0xDDCCBBAA
        in_val = 32'hAABBCCDD; #10;
        if (out_val === 32'hDDCCBBAA) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: in=%h out=%h (expected DDCCBBAA)", in_val, out_val);
        end

        // Test 11: 0xCAFEBABE -> 0xBEBAFECA
        in_val = 32'hCAFEBABE; #10;
        if (out_val === 32'hBEBAFECA) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: in=%h out=%h (expected BEBAFECA)", in_val, out_val);
        end

        // Test 12: Palindrome test 0xABCDDCBA -> 0xBADCCDAB
        in_val = 32'hABCDDCBA; #10;
        if (out_val === 32'hBADCCDAB) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: in=%h out=%h (expected BADCCDAB)", in_val, out_val);
        end

        // Test 13: 0x80000001 -> 0x01000080
        in_val = 32'h80000001; #10;
        if (out_val === 32'h01000080) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: in=%h out=%h (expected 01000080)", in_val, out_val);
        end

        // Test 14: Double swap test - 0x55AA55AA -> 0xAA55AA55
        in_val = 32'h55AA55AA; #10;
        if (out_val === 32'hAA55AA55) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: in=%h out=%h", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: in=%h out=%h (expected AA55AA55)", in_val, out_val);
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
