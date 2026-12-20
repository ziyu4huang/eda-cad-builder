`timescale 1ns/1ps

module tb_signed_sat_add_8;
    reg [7:0] a;
    reg [7:0] b;
    wire [7:0] result;

    // Instantiate the module under test
    signed_sat_add_8 uut (
        .a(a),
        .b(b),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing signed_sat_add_8...");

        // Test 1: 100 + 50 = 150 -> saturate to 127 (0x7F)
        a = 8'h64; b = 8'h32; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: a=100, b=50, expected result=0x7F(127), got result=0x%02h", result);
        end

        // Test 2: -100 + (-50) = -150 -> saturate to -128 (0x80)
        a = 8'h9C; b = 8'hCE; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: a=-100, b=-50, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 3: 50 + 30 = 80 (0x50)
        a = 8'h32; b = 8'h1E; #10;
        if (result === 8'h50) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: a=50, b=30, expected result=0x50(80), got result=0x%02h", result);
        end

        // Test 4: -50 + (-30) = -80 (0xB0)
        a = 8'hCE; b = 8'hE2; #10;
        if (result === 8'hB0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: a=-50, b=-30, expected result=0xB0(-80), got result=0x%02h", result);
        end

        // Test 5: 127 + 1 = 128 -> saturate to 127 (0x7F)
        a = 8'h7F; b = 8'h01; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: a=127, b=1, expected result=0x7F(127), got result=0x%02h", result);
        end

        // Test 6: -128 + (-1) = -129 -> saturate to -128 (0x80)
        a = 8'h80; b = 8'hFF; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: a=-128, b=-1, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 7: 0 + 0 = 0 (0x00)
        a = 8'h00; b = 8'h00; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: a=0, b=0, expected result=0x00(0), got result=0x%02h", result);
        end

        // Test 8: 127 + 0 = 127 (0x7F)
        a = 8'h7F; b = 8'h00; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: a=127, b=0, expected result=0x7F(127), got result=0x%02h", result);
        end

        // Test 9: -128 + 0 = -128 (0x80)
        a = 8'h80; b = 8'h00; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: a=-128, b=0, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 10: 1 + (-1) = 0 (0x00)
        a = 8'h01; b = 8'hFF; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: a=1, b=-1, expected result=0x00(0), got result=0x%02h", result);
        end

        // Test 11: 50 + (-30) = 20 (0x14)
        a = 8'h32; b = 8'hE2; #10;
        if (result === 8'h14) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: a=50, b=-30, expected result=0x14(20), got result=0x%02h", result);
        end

        // Test 12: -50 + 30 = -20 (0xEC)
        a = 8'hCE; b = 8'h1E; #10;
        if (result === 8'hEC) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: a=-50, b=30, expected result=0xEC(-20), got result=0x%02h", result);
        end

        // Test 13: 64 + 64 = 128 -> saturate to 127 (0x7F)
        a = 8'h40; b = 8'h40; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: a=64, b=64, expected result=0x7F(127), got result=0x%02h", result);
        end

        // Test 14: -64 + (-64) = -128 (0x80), exactly at boundary, no overflow
        a = 8'hC0; b = 8'hC0; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: a=-64, b=-64, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 15: -64 + (-65) = -129 -> saturate to -128 (0x80)
        a = 8'hC0; b = 8'hBF; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: a=-64, b=-65, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 16: 100 + (-100) = 0 (0x00)
        a = 8'h64; b = 8'h9C; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: a=100, b=-100, expected result=0x00(0), got result=0x%02h", result);
        end

        // Test 17: 127 + 127 = 254 -> saturate to 127 (0x7F)
        a = 8'h7F; b = 8'h7F; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: a=127, b=127, expected result=0x7F(127), got result=0x%02h", result);
        end

        // Test 18: -128 + (-128) = -256 -> saturate to -128 (0x80)
        a = 8'h80; b = 8'h80; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: a=-128, b=-128, expected result=0x80(-128), got result=0x%02h", result);
        end

        // Test 19: 1 + 1 = 2 (0x02)
        a = 8'h01; b = 8'h01; #10;
        if (result === 8'h02) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: a=1, b=1, expected result=0x02(2), got result=0x%02h", result);
        end

        // Test 20: -1 + (-1) = -2 (0xFE)
        a = 8'hFF; b = 8'hFF; #10;
        if (result === 8'hFE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: a=-1, b=-1, expected result=0xFE(-2), got result=0x%02h", result);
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
