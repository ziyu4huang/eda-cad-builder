`timescale 1ns/1ps

module tb_shift_compare;
    reg [7:0] data;
    reg [2:0] shamt;
    wire [7:0] logical_result;
    wire [7:0] arith_result;
    wire differs;

    // Instantiate the module under test
    shift_compare uut (
        .data(data),
        .shamt(shamt),
        .logical_result(logical_result),
        .arith_result(arith_result),
        .differs(differs)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_log;
        input [7:0] exp_arith;
        input exp_diff;
        input integer test_num;
        begin
            if (logical_result === exp_log && arith_result === exp_arith && differs === exp_diff) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: data=0x%02h shamt=%0d log=0x%02h arith=0x%02h diff=%b", test_num, data, shamt, logical_result, arith_result, differs);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=0x%02h shamt=%0d log=0x%02h(exp 0x%02h) arith=0x%02h(exp 0x%02h) diff=%b(exp %b)", test_num, data, shamt, logical_result, exp_log, arith_result, exp_arith, differs, exp_diff);
            end
        end
    endtask

    initial begin
        $display("Testing shift_compare...");

        // --- Positive numbers: differs should be 0 ---
        // Test 1: 0x7F >> 0 -> both 0x7F, differs=0
        data = 8'h7F; shamt = 3'd0; #10; check(8'h7F, 8'h7F, 1'b0, 1);

        // Test 2: 0x7F >> 1 -> both 0x3F, differs=0
        data = 8'h7F; shamt = 3'd1; #10; check(8'h3F, 8'h3F, 1'b0, 2);

        // Test 3: 0x7F >> 4 -> both 0x07, differs=0
        data = 8'h7F; shamt = 3'd4; #10; check(8'h07, 8'h07, 1'b0, 3);

        // Test 4: 0x7F >> 7 -> both 0x00, differs=0
        data = 8'h7F; shamt = 3'd7; #10; check(8'h00, 8'h00, 1'b0, 4);

        // Test 5: 0x55 >> 2 -> both 0x15, differs=0
        data = 8'h55; shamt = 3'd2; #10; check(8'h15, 8'h15, 1'b0, 5);

        // Test 6: 0x01 >> 1 -> both 0x00, differs=0
        data = 8'h01; shamt = 3'd1; #10; check(8'h00, 8'h00, 1'b0, 6);

        // --- Zero shift: differs should be 0 regardless of sign ---
        // Test 7: 0x80 >> 0 -> both 0x80, differs=0
        data = 8'h80; shamt = 3'd0; #10; check(8'h80, 8'h80, 1'b0, 7);

        // Test 8: 0xFF >> 0 -> both 0xFF, differs=0
        data = 8'hFF; shamt = 3'd0; #10; check(8'hFF, 8'hFF, 1'b0, 8);

        // Test 9: 0x00 >> 0 -> both 0x00, differs=0
        data = 8'h00; shamt = 3'd0; #10; check(8'h00, 8'h00, 1'b0, 9);

        // --- Negative numbers with shift > 0: differs should be 1 ---
        // Test 10: 0x80 >> 1 -> log=0x40, arith=0xC0, differs=1
        data = 8'h80; shamt = 3'd1; #10; check(8'h40, 8'hC0, 1'b1, 10);

        // Test 11: 0x80 >> 2 -> log=0x20, arith=0xE0, differs=1
        data = 8'h80; shamt = 3'd2; #10; check(8'h20, 8'hE0, 1'b1, 11);

        // Test 12: 0x80 >> 4 -> log=0x08, arith=0xF8, differs=1
        data = 8'h80; shamt = 3'd4; #10; check(8'h08, 8'hF8, 1'b1, 12);

        // Test 13: 0x80 >> 7 -> log=0x01, arith=0xFF, differs=1
        data = 8'h80; shamt = 3'd7; #10; check(8'h01, 8'hFF, 1'b1, 13);

        // Test 14: 0xFF >> 1 -> log=0x7F, arith=0xFF, differs=1
        data = 8'hFF; shamt = 3'd1; #10; check(8'h7F, 8'hFF, 1'b1, 14);

        // Test 15: 0xFF >> 4 -> log=0x0F, arith=0xFF, differs=1
        data = 8'hFF; shamt = 3'd4; #10; check(8'h0F, 8'hFF, 1'b1, 15);

        // Test 16: 0xFF >> 7 -> log=0x01, arith=0xFF, differs=1
        data = 8'hFF; shamt = 3'd7; #10; check(8'h01, 8'hFF, 1'b1, 16);

        // Test 17: 0xA5 >> 3 -> log=0x14, arith=0xF4, differs=1
        data = 8'hA5; shamt = 3'd3; #10; check(8'h14, 8'hF4, 1'b1, 17);

        // Test 18: 0xC0 >> 2 -> log=0x30, arith=0xF0, differs=1
        data = 8'hC0; shamt = 3'd2; #10; check(8'h30, 8'hF0, 1'b1, 18);

        // --- Edge cases ---
        // Test 19: 0x00 >> 5 -> both 0x00, differs=0
        data = 8'h00; shamt = 3'd5; #10; check(8'h00, 8'h00, 1'b0, 19);

        // Test 20: 0xFE >> 1 -> log=0x7F, arith=0xFF, differs=1
        data = 8'hFE; shamt = 3'd1; #10; check(8'h7F, 8'hFF, 1'b1, 20);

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
