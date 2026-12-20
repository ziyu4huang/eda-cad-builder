`timescale 1ns/1ps

module tb_ctz_16;
    reg [15:0] data;
    wire [4:0] count;

    // Instantiate the module under test
    ctz_16 uut (
        .data(data),
        .count(count)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing ctz_16...");

        // Test 1: All zeros -> 16
        data = 16'h0000; #10;
        if (count === 5'd16) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=%h count=%d (expected 16)", data, count);
        end
        // Test 2: LSB set -> 0
        data = 16'h0001; #10;
        if (count === 5'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=%h count=%d (expected 0)", data, count);
        end
        // Test 3: Bit 1 lowest -> 1
        data = 16'h0002; #10;
        if (count === 5'd1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=%h count=%d (expected 1)", data, count);
        end
        // Test 4: Bit 2 lowest -> 2
        data = 16'h0004; #10;
        if (count === 5'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=%h count=%d (expected 2)", data, count);
        end
        // Test 5: Bit 3 lowest -> 3
        data = 16'h0008; #10;
        if (count === 5'd3) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=%h count=%d (expected 3)", data, count);
        end
        // Test 6: Bit 4 lowest -> 4
        data = 16'h0010; #10;
        if (count === 5'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=%h count=%d (expected 4)", data, count);
        end
        // Test 7: Bit 7 lowest -> 7
        data = 16'h0080; #10;
        if (count === 5'd7) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=%h count=%d (expected 7)", data, count);
        end
        // Test 8: Bit 8 lowest -> 8
        data = 16'h0100; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=%h count=%d (expected 8)", data, count);
        end
        // Test 9: Only MSB set -> 15
        data = 16'h8000; #10;
        if (count === 5'd15) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=%h count=%d (expected 15)", data, count);
        end
        // Test 10: All ones -> 0
        data = 16'hFFFF; #10;
        if (count === 5'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=%h count=%d (expected 0)", data, count);
        end
        // Test 11: FF00, bit 8 lowest -> 8
        data = 16'hFF00; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=%h count=%d (expected 8)", data, count);
        end
        // Test 12: FFF0, bit 4 lowest -> 4
        data = 16'hFFF0; #10;
        if (count === 5'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=%h count=%d (expected 4)", data, count);
        end
        // Test 13: F000, bit 12 lowest -> 12
        data = 16'hF000; #10;
        if (count === 5'd12) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=%h count=%d (expected 12)", data, count);
        end
        // Test 14: 0200, bit 9 lowest -> 9
        data = 16'h0200; #10;
        if (count === 5'd9) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=%h count=%d (expected 9)", data, count);
        end
        // Test 15: 0400, bit 10 lowest -> 10
        data = 16'h0400; #10;
        if (count === 5'd10) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=%h count=%d (expected 10)", data, count);
        end
        // Test 16: 0800, bit 11 lowest -> 11
        data = 16'h0800; #10;
        if (count === 5'd11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=%h count=%d (expected 11)", data, count);
        end
        // Test 17: 4000, bit 14 lowest -> 14
        data = 16'h4000; #10;
        if (count === 5'd14) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=%h count=%d (expected 14)", data, count);
        end
        // Test 18: AA00 = 10101010_00000000, bit 9 lowest -> 9
        data = 16'hAA00; #10;
        if (count === 5'd9) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=%h count=%d (expected 9)", data, count);
        end
        // Test 19: 5500 = 01010101_00000000, bit 8 lowest -> 8
        data = 16'h5500; #10;
        if (count === 5'd8) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=%h count=%d (expected 8)", data, count);
        end
        // Test 20: 1234 = 0001_0010_0011_0100, bit 2 lowest -> 2
        data = 16'h1234; #10;
        if (count === 5'd2) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=%h count=%d (expected 2)", data, count);
        end
        // Test 21: 2000, bit 13 lowest -> 13
        data = 16'h2000; #10;
        if (count === 5'd13) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: data=%h count=%d (expected 13)", data, count);
        end
        // Test 22: 0040, bit 6 lowest -> 6
        data = 16'h0040; #10;
        if (count === 5'd6) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: data=%h count=%d (expected 6)", data, count);
        end
        // Test 23: 0020, bit 5 lowest -> 5
        data = 16'h0020; #10;
        if (count === 5'd5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23: data=%h count=%d (expected 5)", data, count);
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
