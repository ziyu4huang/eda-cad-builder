`timescale 1ns/1ps

module tb_gray_counter_comb;
    reg [3:0] binary_count;
    wire [3:0] gray_count;

    // Instantiate the module under test
    gray_counter_comb uut (
        .binary_count(binary_count),
        .gray_count(gray_count)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing gray_counter_comb...");

        // Test 1: binary 0 -> gray 0
        binary_count = 4'd0; #10;
        if (gray_count === 4'h0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: binary_count=%0d, expected gray=0x0, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 2: binary 1 -> gray 1
        binary_count = 4'd1; #10;
        if (gray_count === 4'h1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: binary_count=%0d, expected gray=0x1, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 3: binary 2 -> gray 3
        binary_count = 4'd2; #10;
        if (gray_count === 4'h3) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: binary_count=%0d, expected gray=0x3, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 4: binary 3 -> gray 2
        binary_count = 4'd3; #10;
        if (gray_count === 4'h2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: binary_count=%0d, expected gray=0x2, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 5: binary 4 -> gray 6
        binary_count = 4'd4; #10;
        if (gray_count === 4'h6) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: binary_count=%0d, expected gray=0x6, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 6: binary 5 -> gray 7
        binary_count = 4'd5; #10;
        if (gray_count === 4'h7) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: binary_count=%0d, expected gray=0x7, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 7: binary 6 -> gray 5
        binary_count = 4'd6; #10;
        if (gray_count === 4'h5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: binary_count=%0d, expected gray=0x5, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 8: binary 7 -> gray 4
        binary_count = 4'd7; #10;
        if (gray_count === 4'h4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: binary_count=%0d, expected gray=0x4, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 9: binary 8 -> gray 0xC
        binary_count = 4'd8; #10;
        if (gray_count === 4'hC) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: binary_count=%0d, expected gray=0xC, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 10: binary 9 -> gray 0xD
        binary_count = 4'd9; #10;
        if (gray_count === 4'hD) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: binary_count=%0d, expected gray=0xD, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 11: binary 10 -> gray 0xF
        binary_count = 4'd10; #10;
        if (gray_count === 4'hF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: binary_count=%0d, expected gray=0xF, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 12: binary 11 -> gray 0xE
        binary_count = 4'd11; #10;
        if (gray_count === 4'hE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: binary_count=%0d, expected gray=0xE, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 13: binary 12 -> gray 0xA
        binary_count = 4'd12; #10;
        if (gray_count === 4'hA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: binary_count=%0d, expected gray=0xA, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 14: binary 13 -> gray 0xB
        binary_count = 4'd13; #10;
        if (gray_count === 4'hB) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: binary_count=%0d, expected gray=0xB, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 15: binary 14 -> gray 0x9
        binary_count = 4'd14; #10;
        if (gray_count === 4'h9) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: binary_count=%0d, expected gray=0x9, got gray=0x%01h", binary_count, gray_count);
        end

        // Test 16: binary 15 -> gray 0x8
        binary_count = 4'd15; #10;
        if (gray_count === 4'h8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: binary_count=%0d, expected gray=0x8, got gray=0x%01h", binary_count, gray_count);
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
