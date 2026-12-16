`timescale 1ns/1ps

module tb_onehot_to_bin;
    reg [15:0] onehot;
    wire [3:0] bin_out;
    wire valid;

    // Instantiate the module under test
    onehot_to_bin uut (
        .onehot(onehot),
        .bin_out(bin_out),
        .valid(valid)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing onehot_to_bin...");

        // Test 1: onehot=0x0001 -> bin_out=0, valid=1
        onehot = 16'h0001; #10;
        if (bin_out === 4'd0 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: onehot=0x%04h, expected bin_out=0 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 2: onehot=0x0002 -> bin_out=1, valid=1
        onehot = 16'h0002; #10;
        if (bin_out === 4'd1 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: onehot=0x%04h, expected bin_out=1 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 3: onehot=0x0004 -> bin_out=2, valid=1
        onehot = 16'h0004; #10;
        if (bin_out === 4'd2 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: onehot=0x%04h, expected bin_out=2 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 4: onehot=0x0008 -> bin_out=3, valid=1
        onehot = 16'h0008; #10;
        if (bin_out === 4'd3 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: onehot=0x%04h, expected bin_out=3 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 5: onehot=0x0010 -> bin_out=4, valid=1
        onehot = 16'h0010; #10;
        if (bin_out === 4'd4 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: onehot=0x%04h, expected bin_out=4 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 6: onehot=0x0020 -> bin_out=5, valid=1
        onehot = 16'h0020; #10;
        if (bin_out === 4'd5 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: onehot=0x%04h, expected bin_out=5 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 7: onehot=0x0040 -> bin_out=6, valid=1
        onehot = 16'h0040; #10;
        if (bin_out === 4'd6 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: onehot=0x%04h, expected bin_out=6 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 8: onehot=0x0080 -> bin_out=7, valid=1
        onehot = 16'h0080; #10;
        if (bin_out === 4'd7 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: onehot=0x%04h, expected bin_out=7 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 9: onehot=0x0100 -> bin_out=8, valid=1
        onehot = 16'h0100; #10;
        if (bin_out === 4'd8 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: onehot=0x%04h, expected bin_out=8 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 10: onehot=0x0200 -> bin_out=9, valid=1
        onehot = 16'h0200; #10;
        if (bin_out === 4'd9 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: onehot=0x%04h, expected bin_out=9 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 11: onehot=0x0400 -> bin_out=10, valid=1
        onehot = 16'h0400; #10;
        if (bin_out === 4'd10 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: onehot=0x%04h, expected bin_out=10 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 12: onehot=0x0800 -> bin_out=11, valid=1
        onehot = 16'h0800; #10;
        if (bin_out === 4'd11 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: onehot=0x%04h, expected bin_out=11 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 13: onehot=0x1000 -> bin_out=12, valid=1
        onehot = 16'h1000; #10;
        if (bin_out === 4'd12 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: onehot=0x%04h, expected bin_out=12 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 14: onehot=0x2000 -> bin_out=13, valid=1
        onehot = 16'h2000; #10;
        if (bin_out === 4'd13 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: onehot=0x%04h, expected bin_out=13 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 15: onehot=0x4000 -> bin_out=14, valid=1
        onehot = 16'h4000; #10;
        if (bin_out === 4'd14 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: onehot=0x%04h, expected bin_out=14 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 16: onehot=0x8000 -> bin_out=15, valid=1
        onehot = 16'h8000; #10;
        if (bin_out === 4'd15 && valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: onehot=0x%04h, expected bin_out=15 valid=1, got bin_out=%0d valid=%b", onehot, bin_out, valid);
        end

        // Test 17: onehot=0x0000 (no bits set) -> valid=0
        onehot = 16'h0000; #10;
        if (valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: onehot=0x%04h, expected valid=0, got valid=%b bin_out=%0d", onehot, valid, bin_out);
        end

        // Test 18: onehot=0x0003 (two adjacent bits set) -> valid=0
        onehot = 16'h0003; #10;
        if (valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: onehot=0x%04h, expected valid=0, got valid=%b bin_out=%0d", onehot, valid, bin_out);
        end

        // Test 19: onehot=0xFFFF (all bits set) -> valid=0
        onehot = 16'hFFFF; #10;
        if (valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: onehot=0x%04h, expected valid=0, got valid=%b bin_out=%0d", onehot, valid, bin_out);
        end

        // Test 20: onehot=0x8001 (two non-adjacent bits set) -> valid=0
        onehot = 16'h8001; #10;
        if (valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: onehot=0x%04h, expected valid=0, got valid=%b bin_out=%0d", onehot, valid, bin_out);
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
