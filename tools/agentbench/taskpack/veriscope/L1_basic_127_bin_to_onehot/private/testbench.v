`timescale 1ns/1ps

module tb_bin_to_onehot;
    reg [3:0] bin_in;
    wire [15:0] onehot;

    // Instantiate the module under test
    bin_to_onehot uut (
        .bin_in(bin_in),
        .onehot(onehot)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bin_to_onehot...");

        // Test 1: bin_in=0 -> onehot=0x0001
        bin_in = 4'd0; #10;
        if (onehot === 16'h0001) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: bin_in=%0d, expected onehot=0x0001, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 2: bin_in=1 -> onehot=0x0002
        bin_in = 4'd1; #10;
        if (onehot === 16'h0002) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: bin_in=%0d, expected onehot=0x0002, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 3: bin_in=2 -> onehot=0x0004
        bin_in = 4'd2; #10;
        if (onehot === 16'h0004) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: bin_in=%0d, expected onehot=0x0004, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 4: bin_in=3 -> onehot=0x0008
        bin_in = 4'd3; #10;
        if (onehot === 16'h0008) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: bin_in=%0d, expected onehot=0x0008, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 5: bin_in=4 -> onehot=0x0010
        bin_in = 4'd4; #10;
        if (onehot === 16'h0010) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: bin_in=%0d, expected onehot=0x0010, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 6: bin_in=5 -> onehot=0x0020
        bin_in = 4'd5; #10;
        if (onehot === 16'h0020) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: bin_in=%0d, expected onehot=0x0020, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 7: bin_in=6 -> onehot=0x0040
        bin_in = 4'd6; #10;
        if (onehot === 16'h0040) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: bin_in=%0d, expected onehot=0x0040, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 8: bin_in=7 -> onehot=0x0080
        bin_in = 4'd7; #10;
        if (onehot === 16'h0080) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: bin_in=%0d, expected onehot=0x0080, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 9: bin_in=8 -> onehot=0x0100
        bin_in = 4'd8; #10;
        if (onehot === 16'h0100) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: bin_in=%0d, expected onehot=0x0100, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 10: bin_in=9 -> onehot=0x0200
        bin_in = 4'd9; #10;
        if (onehot === 16'h0200) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: bin_in=%0d, expected onehot=0x0200, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 11: bin_in=10 -> onehot=0x0400
        bin_in = 4'd10; #10;
        if (onehot === 16'h0400) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: bin_in=%0d, expected onehot=0x0400, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 12: bin_in=11 -> onehot=0x0800
        bin_in = 4'd11; #10;
        if (onehot === 16'h0800) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: bin_in=%0d, expected onehot=0x0800, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 13: bin_in=12 -> onehot=0x1000
        bin_in = 4'd12; #10;
        if (onehot === 16'h1000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: bin_in=%0d, expected onehot=0x1000, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 14: bin_in=13 -> onehot=0x2000
        bin_in = 4'd13; #10;
        if (onehot === 16'h2000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: bin_in=%0d, expected onehot=0x2000, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 15: bin_in=14 -> onehot=0x4000
        bin_in = 4'd14; #10;
        if (onehot === 16'h4000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: bin_in=%0d, expected onehot=0x4000, got onehot=0x%04h", bin_in, onehot);
        end

        // Test 16: bin_in=15 -> onehot=0x8000
        bin_in = 4'd15; #10;
        if (onehot === 16'h8000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: bin_in=%0d, expected onehot=0x8000, got onehot=0x%04h", bin_in, onehot);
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
