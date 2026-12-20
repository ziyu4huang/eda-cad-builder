`timescale 1ns/1ps

module tb_popcount_16;
    reg [15:0] data;
    wire [4:0] count;

    // Instantiate the module under test
    popcount_16 uut (
        .data(data),
        .count(count)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing popcount_16...");

        // Test 1: all zeros -> 0
        data = 16'h0000; #10;
        if (count === 5'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=0x0000, expected count=0, got %0d", count);
        end

        // Test 2: all ones -> 16
        data = 16'hFFFF; #10;
        if (count === 5'd16) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=0xFFFF, expected count=16, got %0d", count);
        end

        // Test 3: single bit set (LSB) -> 1
        data = 16'h0001; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=0x0001, expected count=1, got %0d", count);
        end

        // Test 4: single bit set (MSB) -> 1
        data = 16'h8000; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=0x8000, expected count=1, got %0d", count);
        end

        // Test 5: alternating bits 0101... -> 8
        data = 16'h5555; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=0x5555, expected count=8, got %0d", count);
        end

        // Test 6: alternating bits 1010... -> 8
        data = 16'hAAAA; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=0xAAAA, expected count=8, got %0d", count);
        end

        // Test 7: lower byte all ones -> 8
        data = 16'h00FF; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=0x00FF, expected count=8, got %0d", count);
        end

        // Test 8: upper byte all ones -> 8
        data = 16'hFF00; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=0xFF00, expected count=8, got %0d", count);
        end

        // Test 9: 0x0002 -> 1
        data = 16'h0002; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=0x0002, expected count=1, got %0d", count);
        end

        // Test 10: 0x0003 -> 2
        data = 16'h0003; #10;
        if (count === 5'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=0x0003, expected count=2, got %0d", count);
        end

        // Test 11: 0x1234 = 0001_0010_0011_0100 -> 5
        data = 16'h1234; #10;
        if (count === 5'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=0x1234, expected count=5, got %0d", count);
        end

        // Test 12: 0xFFFE -> 15
        data = 16'hFFFE; #10;
        if (count === 5'd15) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=0xFFFE, expected count=15, got %0d", count);
        end

        // Test 13: 0x7FFF -> 15
        data = 16'h7FFF; #10;
        if (count === 5'd15) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=0x7FFF, expected count=15, got %0d", count);
        end

        // Test 14: 0x8001 -> 2
        data = 16'h8001; #10;
        if (count === 5'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=0x8001, expected count=2, got %0d", count);
        end

        // Test 15: 0x0F0F = 0000_1111_0000_1111 -> 8
        data = 16'h0F0F; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=0x0F0F, expected count=8, got %0d", count);
        end

        // Test 16: 0xF0F0 = 1111_0000_1111_0000 -> 8
        data = 16'hF0F0; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=0xF0F0, expected count=8, got %0d", count);
        end

        // Test 17: 0xDEAD = 1101_1110_1010_1101 -> 11
        data = 16'hDEAD; #10;
        if (count === 5'd11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=0xDEAD, expected count=11, got %0d", count);
        end

        // Test 18: 0xBEEF = 1011_1110_1110_1111 -> 13
        data = 16'hBEEF; #10;
        if (count === 5'd13) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=0xBEEF, expected count=13, got %0d", count);
        end

        // Test 19: 0x0100 -> 1
        data = 16'h0100; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=0x0100, expected count=1, got %0d", count);
        end

        // Test 20: 0x3333 = 0011_0011_0011_0011 -> 8
        data = 16'h3333; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=0x3333, expected count=8, got %0d", count);
        end

        // Test 21: 0x4000 -> 1
        data = 16'h4000; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: data=0x4000, expected count=1, got %0d", count);
        end

        // Test 22: 0xCAFE = 1100_1010_1111_1110 -> 11
        data = 16'hCAFE; #10;
        if (count === 5'd11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: data=0xCAFE, expected count=11, got %0d", count);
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
