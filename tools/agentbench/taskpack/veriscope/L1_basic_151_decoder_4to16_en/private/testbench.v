`timescale 1ns/1ps

module tb_decoder_4to16_en;
    reg [3:0] in_val;
    reg enable;
    wire [15:0] out_val;

    // Instantiate the module under test
    decoder_4to16_en uut (
        .in_val(in_val),
        .enable(enable),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing decoder_4to16_en...");

        // Test 1: enable=0, in_val=0 -> out_val=0x0000
        enable = 1'b0; in_val = 4'd0; #10;
        if (out_val === 16'h0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: enable=%b in_val=%0d out_val=%h (expected 0000)", enable, in_val, out_val);
        end

        // Test 2: enable=0, in_val=7 -> out_val=0x0000
        enable = 1'b0; in_val = 4'd7; #10;
        if (out_val === 16'h0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: enable=%b in_val=%0d out_val=%h (expected 0000)", enable, in_val, out_val);
        end

        // Test 3: enable=0, in_val=15 -> out_val=0x0000
        enable = 1'b0; in_val = 4'd15; #10;
        if (out_val === 16'h0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: enable=%b in_val=%0d out_val=%h (expected 0000)", enable, in_val, out_val);
        end

        // Test 4: enable=0, in_val=10 -> out_val=0x0000
        enable = 1'b0; in_val = 4'd10; #10;
        if (out_val === 16'h0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: enable=%b in_val=%0d out_val=%h (expected 0000)", enable, in_val, out_val);
        end

        // Test 5: enable=1, in_val=0 -> out_val=0x0001
        enable = 1'b1; in_val = 4'd0; #10;
        if (out_val === 16'h0001) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: enable=%b in_val=%0d out_val=%h (expected 0001)", enable, in_val, out_val);
        end

        // Test 6: enable=1, in_val=1 -> out_val=0x0002
        enable = 1'b1; in_val = 4'd1; #10;
        if (out_val === 16'h0002) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: enable=%b in_val=%0d out_val=%h (expected 0002)", enable, in_val, out_val);
        end

        // Test 7: enable=1, in_val=2 -> out_val=0x0004
        enable = 1'b1; in_val = 4'd2; #10;
        if (out_val === 16'h0004) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: enable=%b in_val=%0d out_val=%h (expected 0004)", enable, in_val, out_val);
        end

        // Test 8: enable=1, in_val=3 -> out_val=0x0008
        enable = 1'b1; in_val = 4'd3; #10;
        if (out_val === 16'h0008) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: enable=%b in_val=%0d out_val=%h (expected 0008)", enable, in_val, out_val);
        end

        // Test 9: enable=1, in_val=4 -> out_val=0x0010
        enable = 1'b1; in_val = 4'd4; #10;
        if (out_val === 16'h0010) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: enable=%b in_val=%0d out_val=%h (expected 0010)", enable, in_val, out_val);
        end

        // Test 10: enable=1, in_val=5 -> out_val=0x0020
        enable = 1'b1; in_val = 4'd5; #10;
        if (out_val === 16'h0020) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: enable=%b in_val=%0d out_val=%h (expected 0020)", enable, in_val, out_val);
        end

        // Test 11: enable=1, in_val=6 -> out_val=0x0040
        enable = 1'b1; in_val = 4'd6; #10;
        if (out_val === 16'h0040) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: enable=%b in_val=%0d out_val=%h (expected 0040)", enable, in_val, out_val);
        end

        // Test 12: enable=1, in_val=7 -> out_val=0x0080
        enable = 1'b1; in_val = 4'd7; #10;
        if (out_val === 16'h0080) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: enable=%b in_val=%0d out_val=%h (expected 0080)", enable, in_val, out_val);
        end

        // Test 13: enable=1, in_val=8 -> out_val=0x0100
        enable = 1'b1; in_val = 4'd8; #10;
        if (out_val === 16'h0100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: enable=%b in_val=%0d out_val=%h (expected 0100)", enable, in_val, out_val);
        end

        // Test 14: enable=1, in_val=9 -> out_val=0x0200
        enable = 1'b1; in_val = 4'd9; #10;
        if (out_val === 16'h0200) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: enable=%b in_val=%0d out_val=%h (expected 0200)", enable, in_val, out_val);
        end

        // Test 15: enable=1, in_val=10 -> out_val=0x0400
        enable = 1'b1; in_val = 4'd10; #10;
        if (out_val === 16'h0400) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: enable=%b in_val=%0d out_val=%h (expected 0400)", enable, in_val, out_val);
        end

        // Test 16: enable=1, in_val=11 -> out_val=0x0800
        enable = 1'b1; in_val = 4'd11; #10;
        if (out_val === 16'h0800) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: enable=%b in_val=%0d out_val=%h (expected 0800)", enable, in_val, out_val);
        end

        // Test 17: enable=1, in_val=12 -> out_val=0x1000
        enable = 1'b1; in_val = 4'd12; #10;
        if (out_val === 16'h1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 17: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: enable=%b in_val=%0d out_val=%h (expected 1000)", enable, in_val, out_val);
        end

        // Test 18: enable=1, in_val=13 -> out_val=0x2000
        enable = 1'b1; in_val = 4'd13; #10;
        if (out_val === 16'h2000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 18: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: enable=%b in_val=%0d out_val=%h (expected 2000)", enable, in_val, out_val);
        end

        // Test 19: enable=1, in_val=14 -> out_val=0x4000
        enable = 1'b1; in_val = 4'd14; #10;
        if (out_val === 16'h4000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 19: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: enable=%b in_val=%0d out_val=%h (expected 4000)", enable, in_val, out_val);
        end

        // Test 20: enable=1, in_val=15 -> out_val=0x8000
        enable = 1'b1; in_val = 4'd15; #10;
        if (out_val === 16'h8000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 20: enable=%b in_val=%0d out_val=%h", enable, in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: enable=%b in_val=%0d out_val=%h (expected 8000)", enable, in_val, out_val);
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
