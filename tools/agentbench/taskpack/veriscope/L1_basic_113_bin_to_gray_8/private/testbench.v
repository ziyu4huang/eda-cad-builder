`timescale 1ns/1ps

module tb_bin_to_gray_8;
    reg [7:0] bin_in;
    wire [7:0] gray_out;

    // Instantiate the module under test
    bin_to_gray_8 uut (
        .bin_in(bin_in),
        .gray_out(gray_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing bin_to_gray_8...");

        // Test 1: 0 -> 0
        bin_in = 8'd0; #10;
        if ((gray_out === 8'h00)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: bin_in=%0d, expected gray=0x00, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 2: 1 -> 1
        bin_in = 8'd1; #10;
        if ((gray_out === 8'h01)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: bin_in=%0d, expected gray=0x01, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 3: 2 -> 3
        bin_in = 8'd2; #10;
        if ((gray_out === 8'h03)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: bin_in=%0d, expected gray=0x03, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 4: 3 -> 2
        bin_in = 8'd3; #10;
        if ((gray_out === 8'h02)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: bin_in=%0d, expected gray=0x02, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 5: 4 -> 6
        bin_in = 8'd4; #10;
        if ((gray_out === 8'h06)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: bin_in=%0d, expected gray=0x06, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 6: 5 -> 7
        bin_in = 8'd5; #10;
        if ((gray_out === 8'h07)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: bin_in=%0d, expected gray=0x07, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 7: 6 -> 5
        bin_in = 8'd6; #10;
        if ((gray_out === 8'h05)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: bin_in=%0d, expected gray=0x05, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 8: 7 -> 4
        bin_in = 8'd7; #10;
        if ((gray_out === 8'h04)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: bin_in=%0d, expected gray=0x04, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 9: 8 -> 12 (0x0C)
        bin_in = 8'd8; #10;
        if ((gray_out === 8'h0C)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: bin_in=%0d, expected gray=0x0C, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 10: 15 -> 8 (0x08)
        bin_in = 8'd15; #10;
        if ((gray_out === 8'h08)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: bin_in=%0d, expected gray=0x08, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 11: 16 -> 24 (0x18)
        bin_in = 8'd16; #10;
        if ((gray_out === 8'h18)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: bin_in=%0d, expected gray=0x18, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 12: 31 -> 16 (0x10)
        bin_in = 8'd31; #10;
        if ((gray_out === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: bin_in=%0d, expected gray=0x10, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 13: 32 -> 48 (0x30)
        bin_in = 8'd32; #10;
        if ((gray_out === 8'h30)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: bin_in=%0d, expected gray=0x30, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 14: 63 -> 32 (0x20)
        bin_in = 8'd63; #10;
        if ((gray_out === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: bin_in=%0d, expected gray=0x20, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 15: 64 -> 96 (0x60)
        bin_in = 8'd64; #10;
        if ((gray_out === 8'h60)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: bin_in=%0d, expected gray=0x60, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 16: 127 -> 64 (0x40)
        bin_in = 8'd127; #10;
        if ((gray_out === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: bin_in=%0d, expected gray=0x40, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 17: 128 -> 192 (0xC0)
        bin_in = 8'd128; #10;
        if ((gray_out === 8'hC0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: bin_in=%0d, expected gray=0xC0, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 18: 255 -> 128 (0x80)
        bin_in = 8'd255; #10;
        if ((gray_out === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: bin_in=%0d, expected gray=0x80, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 19: 170 (0xAA) -> 0xAA ^ 0x55 = 0xFF
        bin_in = 8'hAA; #10;
        if ((gray_out === 8'hFF)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: bin_in=0x%02h, expected gray=0xFF, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 20: 85 (0x55) -> 0x55 ^ 0x2A = 0x7F
        bin_in = 8'h55; #10;
        if ((gray_out === 8'h7F)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: bin_in=0x%02h, expected gray=0x7F, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 21: 100 (0x64) -> 0x64 ^ 0x32 = 0x56
        bin_in = 8'd100; #10;
        if ((gray_out === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: bin_in=%0d, expected gray=0x56, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 22: 200 (0xC8) -> 0xC8 ^ 0x64 = 0xAC
        bin_in = 8'd200; #10;
        if ((gray_out === 8'hAC)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: bin_in=%0d, expected gray=0xAC, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 23: 10 -> 10 ^ 5 = 15 (0x0F)
        bin_in = 8'd10; #10;
        if ((gray_out === 8'h0F)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23: bin_in=%0d, expected gray=0x0F, got gray=0x%02h", bin_in, gray_out);
        end

        // Test 24: 254 (0xFE) -> 0xFE ^ 0x7F = 0x81
        bin_in = 8'hFE; #10;
        if ((gray_out === 8'h81)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24: bin_in=0x%02h, expected gray=0x81, got gray=0x%02h", bin_in, gray_out);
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
