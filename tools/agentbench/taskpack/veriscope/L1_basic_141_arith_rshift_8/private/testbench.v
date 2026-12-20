`timescale 1ns/1ps

module tb_arith_rshift_8;
    reg [7:0] data;
    reg [2:0] shamt;
    wire [7:0] result;

    // Instantiate the module under test
    arith_rshift_8 uut (
        .data(data),
        .shamt(shamt),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp;
        input integer test_num;
        begin
            if (result === exp) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: data=0x%02h shamt=%0d result=0x%02h", test_num, data, shamt, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=0x%02h shamt=%0d result=0x%02h (expected 0x%02h)", test_num, data, shamt, result, exp);
            end
        end
    endtask

    initial begin
        $display("Testing arith_rshift_8...");

        // --- Positive data shifts: 0x7F (0111_1111) >> 0..7 ---
        // Test 1: 0x7F >> 0 = 0x7F
        data = 8'h7F; shamt = 3'd0; #10; check(8'h7F, 1);

        // Test 2: 0x7F >> 1 = 0x3F
        data = 8'h7F; shamt = 3'd1; #10; check(8'h3F, 2);

        // Test 3: 0x7F >> 2 = 0x1F
        data = 8'h7F; shamt = 3'd2; #10; check(8'h1F, 3);

        // Test 4: 0x7F >> 3 = 0x0F
        data = 8'h7F; shamt = 3'd3; #10; check(8'h0F, 4);

        // Test 5: 0x7F >> 4 = 0x07
        data = 8'h7F; shamt = 3'd4; #10; check(8'h07, 5);

        // Test 6: 0x7F >> 5 = 0x03
        data = 8'h7F; shamt = 3'd5; #10; check(8'h03, 6);

        // Test 7: 0x7F >> 6 = 0x01
        data = 8'h7F; shamt = 3'd6; #10; check(8'h01, 7);

        // Test 8: 0x7F >> 7 = 0x00
        data = 8'h7F; shamt = 3'd7; #10; check(8'h00, 8);

        // --- Negative data shifts: 0x80 (1000_0000, -128) >> 0..7 ---
        // Test 9: 0x80 >> 0 = 0x80
        data = 8'h80; shamt = 3'd0; #10; check(8'h80, 9);

        // Test 10: 0x80 >> 1 = 0xC0
        data = 8'h80; shamt = 3'd1; #10; check(8'hC0, 10);

        // Test 11: 0x80 >> 2 = 0xE0
        data = 8'h80; shamt = 3'd2; #10; check(8'hE0, 11);

        // Test 12: 0x80 >> 3 = 0xF0
        data = 8'h80; shamt = 3'd3; #10; check(8'hF0, 12);

        // Test 13: 0x80 >> 4 = 0xF8
        data = 8'h80; shamt = 3'd4; #10; check(8'hF8, 13);

        // Test 14: 0x80 >> 5 = 0xFC
        data = 8'h80; shamt = 3'd5; #10; check(8'hFC, 14);

        // Test 15: 0x80 >> 6 = 0xFE
        data = 8'h80; shamt = 3'd6; #10; check(8'hFE, 15);

        // Test 16: 0x80 >> 7 = 0xFF
        data = 8'h80; shamt = 3'd7; #10; check(8'hFF, 16);

        // --- Negative data shifts: 0xFF (1111_1111, -1) >> 0..3 ---
        // Test 17: 0xFF >> 0 = 0xFF
        data = 8'hFF; shamt = 3'd0; #10; check(8'hFF, 17);

        // Test 18: 0xFF >> 1 = 0xFF
        data = 8'hFF; shamt = 3'd1; #10; check(8'hFF, 18);

        // Test 19: 0xFF >> 2 = 0xFF
        data = 8'hFF; shamt = 3'd2; #10; check(8'hFF, 19);

        // Test 20: 0xFF >> 3 = 0xFF
        data = 8'hFF; shamt = 3'd3; #10; check(8'hFF, 20);

        // --- Various patterns ---
        // Test 21: 0xA5 (1010_0101) >> 4 = 0xFA (1111_1010)
        data = 8'hA5; shamt = 3'd4; #10; check(8'hFA, 21);

        // Test 22: 0x55 (0101_0101) >> 3 = 0x0A (0000_1010)
        data = 8'h55; shamt = 3'd3; #10; check(8'h0A, 22);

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
