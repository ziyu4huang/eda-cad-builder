`timescale 1ns/1ps

module tb_barrel_shifter_8;
    reg [7:0] data;
    reg [2:0] shamt;
    reg dir;
    wire [7:0] result;

    // Instantiate the module under test
    barrel_shifter_8 uut (
        .data(data),
        .shamt(shamt),
        .dir(dir),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing barrel_shifter_8...");

        // Test 1: Left shift 0xFF by 0
        data = 8'hFF; shamt = 3'd0; dir = 1'b0; #10;
        if (result === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=%h shamt=%d dir=%b result=%h (expected FF)", data, shamt, dir, result);
        end
        // Test 2: Left shift 0xFF by 1
        data = 8'hFF; shamt = 3'd1; dir = 1'b0; #10;
        if (result === 8'hFE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=%h shamt=%d dir=%b result=%h (expected FE)", data, shamt, dir, result);
        end
        // Test 3: Left shift 0xFF by 2
        data = 8'hFF; shamt = 3'd2; dir = 1'b0; #10;
        if (result === 8'hFC) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=%h shamt=%d dir=%b result=%h (expected FC)", data, shamt, dir, result);
        end
        // Test 4: Left shift 0xFF by 4
        data = 8'hFF; shamt = 3'd4; dir = 1'b0; #10;
        if (result === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=%h shamt=%d dir=%b result=%h (expected F0)", data, shamt, dir, result);
        end
        // Test 5: Left shift 0xFF by 7
        data = 8'hFF; shamt = 3'd7; dir = 1'b0; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=%h shamt=%d dir=%b result=%h (expected 80)", data, shamt, dir, result);
        end
        // Test 6: Left shift 0x01 by 3
        data = 8'h01; shamt = 3'd3; dir = 1'b0; #10;
        if (result === 8'h08) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=%h shamt=%d dir=%b result=%h (expected 08)", data, shamt, dir, result);
        end
        // Test 7: Left shift 0x01 by 7
        data = 8'h01; shamt = 3'd7; dir = 1'b0; #10;
        if (result === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=%h shamt=%d dir=%b result=%h (expected 80)", data, shamt, dir, result);
        end
        // Test 8: Left shift 0xA5 by 1 (10100101 << 1 = 01001010 = 0x4A)
        data = 8'hA5; shamt = 3'd1; dir = 1'b0; #10;
        if (result === 8'h4A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=%h shamt=%d dir=%b result=%h (expected 4A)", data, shamt, dir, result);
        end
        // Test 9: Left shift 0x0F by 4
        data = 8'h0F; shamt = 3'd4; dir = 1'b0; #10;
        if (result === 8'hF0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=%h shamt=%d dir=%b result=%h (expected F0)", data, shamt, dir, result);
        end
        // Test 10: Left shift 0x81 by 2 (10000001 << 2 = 00000100 = 0x04)
        data = 8'h81; shamt = 3'd2; dir = 1'b0; #10;
        if (result === 8'h04) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=%h shamt=%d dir=%b result=%h (expected 04)", data, shamt, dir, result);
        end
        // Test 11: Right shift 0xFF by 1
        data = 8'hFF; shamt = 3'd1; dir = 1'b1; #10;
        if (result === 8'h7F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=%h shamt=%d dir=%b result=%h (expected 7F)", data, shamt, dir, result);
        end
        // Test 12: Right shift 0xFF by 4
        data = 8'hFF; shamt = 3'd4; dir = 1'b1; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=%h shamt=%d dir=%b result=%h (expected 0F)", data, shamt, dir, result);
        end
        // Test 13: Right shift 0xFF by 7
        data = 8'hFF; shamt = 3'd7; dir = 1'b1; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=%h shamt=%d dir=%b result=%h (expected 01)", data, shamt, dir, result);
        end
        // Test 14: Right shift 0x80 by 7
        data = 8'h80; shamt = 3'd7; dir = 1'b1; #10;
        if (result === 8'h01) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=%h shamt=%d dir=%b result=%h (expected 01)", data, shamt, dir, result);
        end
        // Test 15: Right shift 0x80 by 1
        data = 8'h80; shamt = 3'd1; dir = 1'b1; #10;
        if (result === 8'h40) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=%h shamt=%d dir=%b result=%h (expected 40)", data, shamt, dir, result);
        end
        // Test 16: Right shift 0x0F by 2 (00001111 >> 2 = 00000011 = 0x03)
        data = 8'h0F; shamt = 3'd2; dir = 1'b1; #10;
        if (result === 8'h03) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=%h shamt=%d dir=%b result=%h (expected 03)", data, shamt, dir, result);
        end
        // Test 17: Right shift 0xA5 by 1 (10100101 >> 1 = 01010010 = 0x52)
        data = 8'hA5; shamt = 3'd1; dir = 1'b1; #10;
        if (result === 8'h52) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=%h shamt=%d dir=%b result=%h (expected 52)", data, shamt, dir, result);
        end
        // Test 18: Right shift 0xF0 by 4
        data = 8'hF0; shamt = 3'd4; dir = 1'b1; #10;
        if (result === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=%h shamt=%d dir=%b result=%h (expected 0F)", data, shamt, dir, result);
        end
        // Test 19: Right shift 0x01 by 1
        data = 8'h01; shamt = 3'd1; dir = 1'b1; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19: data=%h shamt=%d dir=%b result=%h (expected 00)", data, shamt, dir, result);
        end
        // Test 20: Right shift 0x55 by 3 (01010101 >> 3 = 00001010 = 0x0A)
        data = 8'h55; shamt = 3'd3; dir = 1'b1; #10;
        if (result === 8'h0A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20: data=%h shamt=%d dir=%b result=%h (expected 0A)", data, shamt, dir, result);
        end
        // Test 21: Right shift 0x00 by 0 (edge case: no shift, zero data)
        data = 8'h00; shamt = 3'd0; dir = 1'b1; #10;
        if (result === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21: data=%h shamt=%d dir=%b result=%h (expected 00)", data, shamt, dir, result);
        end
        // Test 22: Left shift 0x3C by 3 (00111100 << 3 = 11100000 = 0xE0)
        data = 8'h3C; shamt = 3'd3; dir = 1'b0; #10;
        if (result === 8'hE0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22: data=%h shamt=%d dir=%b result=%h (expected E0)", data, shamt, dir, result);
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
