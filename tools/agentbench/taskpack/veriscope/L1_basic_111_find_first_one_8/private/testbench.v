`timescale 1ns/1ps

module tb_find_first_one_8;
    reg [7:0] data;
    wire [2:0] position;
    wire valid;

    // Instantiate the module under test
    find_first_one_8 uut (
        .data(data),
        .position(position),
        .valid(valid)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing find_first_one_8...");

        // Test 1: All zeros - valid should be 0
        data = 8'h00; #10;
        if ((valid === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: data=0x%02h, expected valid=0, got valid=%b position=%0d", data, valid, position);
        end

        // Test 2: Only bit 0 set
        data = 8'h01; #10;
        if ((position === 3'd0) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: data=0x%02h, expected pos=0 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 3: Only bit 1 set
        data = 8'h02; #10;
        if ((position === 3'd1) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: data=0x%02h, expected pos=1 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 4: Only bit 2 set
        data = 8'h04; #10;
        if ((position === 3'd2) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: data=0x%02h, expected pos=2 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 5: Only bit 3 set
        data = 8'h08; #10;
        if ((position === 3'd3) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: data=0x%02h, expected pos=3 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 6: Only bit 4 set
        data = 8'h10; #10;
        if ((position === 3'd4) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: data=0x%02h, expected pos=4 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 7: Only bit 5 set
        data = 8'h20; #10;
        if ((position === 3'd5) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: data=0x%02h, expected pos=5 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 8: Only bit 6 set
        data = 8'h40; #10;
        if ((position === 3'd6) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: data=0x%02h, expected pos=6 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 9: Only bit 7 set
        data = 8'h80; #10;
        if ((position === 3'd7) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: data=0x%02h, expected pos=7 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 10: All bits set - first one at position 0
        data = 8'hFF; #10;
        if ((position === 3'd0) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: data=0x%02h, expected pos=0 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 11: 0x30 = 00110000, first one at bit 4
        data = 8'h30; #10;
        if ((position === 3'd4) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: data=0x%02h, expected pos=4 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 12: 0x0C = 00001100, first one at bit 2
        data = 8'h0C; #10;
        if ((position === 3'd2) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: data=0x%02h, expected pos=2 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 13: 0xFE = 11111110, first one at bit 1
        data = 8'hFE; #10;
        if ((position === 3'd1) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: data=0x%02h, expected pos=1 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 14: 0xF0 = 11110000, first one at bit 4
        data = 8'hF0; #10;
        if ((position === 3'd4) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: data=0x%02h, expected pos=4 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 15: 0xC0 = 11000000, first one at bit 6
        data = 8'hC0; #10;
        if ((position === 3'd6) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: data=0x%02h, expected pos=6 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 16: 0xA4 = 10100100, first one at bit 2
        data = 8'hA4; #10;
        if ((position === 3'd2) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: data=0x%02h, expected pos=2 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 17: 0x48 = 01001000, first one at bit 3
        data = 8'h48; #10;
        if ((position === 3'd3) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17: data=0x%02h, expected pos=3 valid=1, got pos=%0d valid=%b", data, position, valid);
        end

        // Test 18: 0xE0 = 11100000, first one at bit 5
        data = 8'hE0; #10;
        if ((position === 3'd5) && (valid === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18: data=0x%02h, expected pos=5 valid=1, got pos=%0d valid=%b", data, position, valid);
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
