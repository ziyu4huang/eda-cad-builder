`timescale 1ns/1ps

module tb_priority_encoder_16;
    reg [15:0] in;
    wire [3:0] out;
    wire valid;

    // Instantiate the module under test
    priority_encoder_16 uut (
        .in(in),
        .out(out),
        .valid(valid)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing priority_encoder_16...");

        // Test 1: No inputs active
        in = 16'h0000; #10;
        if ((valid === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in=0x%04h, expected valid=0, got valid=%b out=%0d", in, valid, out);
        end

        // Test 2: Only bit 0
        in = 16'h0001; #10;
        if ((out === 4'd0) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in=0x%04h, expected out=0 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 3: Only bit 1
        in = 16'h0002; #10;
        if ((out === 4'd1) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in=0x%04h, expected out=1 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 4: Only bit 2
        in = 16'h0004; #10;
        if ((out === 4'd2) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in=0x%04h, expected out=2 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 5: Only bit 3
        in = 16'h0008; #10;
        if ((out === 4'd3) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in=0x%04h, expected out=3 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 6: Only bit 4
        in = 16'h0010; #10;
        if ((out === 4'd4) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in=0x%04h, expected out=4 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 7: Only bit 5
        in = 16'h0020; #10;
        if ((out === 4'd5) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in=0x%04h, expected out=5 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 8: Only bit 6
        in = 16'h0040; #10;
        if ((out === 4'd6) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in=0x%04h, expected out=6 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 9: Only bit 7
        in = 16'h0080; #10;
        if ((out === 4'd7) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: in=0x%04h, expected out=7 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 10: Only bit 8
        in = 16'h0100; #10;
        if ((out === 4'd8) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: in=0x%04h, expected out=8 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 11: Only bit 9
        in = 16'h0200; #10;
        if ((out === 4'd9) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: in=0x%04h, expected out=9 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 12: Only bit 10
        in = 16'h0400; #10;
        if ((out === 4'd10) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: in=0x%04h, expected out=10 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 13: Only bit 11
        in = 16'h0800; #10;
        if ((out === 4'd11) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: in=0x%04h, expected out=11 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 14: Only bit 12
        in = 16'h1000; #10;
        if ((out === 4'd12) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: in=0x%04h, expected out=12 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 15: Only bit 13
        in = 16'h2000; #10;
        if ((out === 4'd13) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: in=0x%04h, expected out=13 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 16: Only bit 14
        in = 16'h4000; #10;
        if ((out === 4'd14) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: in=0x%04h, expected out=14 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 17: Only bit 15
        in = 16'h8000; #10;
        if ((out === 4'd15) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: in=0x%04h, expected out=15 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 18: Lower 8 bits all set, highest is bit 7
        in = 16'h00FF; #10;
        if ((out === 4'd7) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: in=0x%04h, expected out=7 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 19: Lower 12 bits set, highest is bit 11
        in = 16'h0FFF; #10;
        if ((out === 4'd11) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: in=0x%04h, expected out=11 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 20: All bits set, highest is bit 15
        in = 16'hFFFF; #10;
        if ((out === 4'd15) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: in=0x%04h, expected out=15 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 21: Scattered bits, highest is bit 10
        in = 16'h0421; #10;
        if ((out === 4'd10) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: in=0x%04h, expected out=10 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 22: Upper nibble active, highest is bit 13
        in = 16'h2100; #10;
        if ((out === 4'd13) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: in=0x%04h, expected out=13 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 23: Two adjacent bits, highest is bit 5
        in = 16'h0030; #10;
        if ((out === 4'd5) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23: in=0x%04h, expected out=5 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 24: Alternating bits pattern, highest is bit 14
        in = 16'h5555; #10;
        if ((out === 4'd14) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24: in=0x%04h, expected out=14 valid=1, got out=%0d valid=%b", in, out, valid);
        end

        // Test 25: Bits 3 and 0 set, highest is bit 3
        in = 16'h0009; #10;
        if ((out === 4'd3) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25: in=0x%04h, expected out=3 valid=1, got out=%0d valid=%b", in, out, valid);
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
