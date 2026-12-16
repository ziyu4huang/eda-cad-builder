`timescale 1ns/1ps

module tb_mag_with_sign;
    reg [7:0] twos_comp;
    wire [6:0] magnitude;
    wire sign;

    mag_with_sign uut (
        .twos_comp(twos_comp),
        .magnitude(magnitude),
        .sign(sign)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] tc_in;
        input [6:0] exp_mag;
        input exp_sign;
        input integer test_num;
        begin
            twos_comp = tc_in;
            #10;
            if (magnitude === exp_mag && sign === exp_sign) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: twos_comp=8'h%02h -> magnitude=%0d sign=%b (expected mag=%0d sign=%b)",
                         test_num, tc_in, magnitude, sign, exp_mag, exp_sign);
            end
        end
    endtask

    initial begin
        $display("Testing mag_with_sign...");

        // Test 1: Zero
        check(8'h00, 7'd0, 1'b0, 1);

        // Test 2: Positive 1
        check(8'h01, 7'd1, 1'b0, 2);

        // Test 3: Positive 127 (max positive)
        check(8'h7F, 7'd127, 1'b0, 3);

        // Test 4: Negative -1 (0xFF)
        check(8'hFF, 7'd1, 1'b1, 4);

        // Test 5: Negative -127 (0x81)
        check(8'h81, 7'd127, 1'b1, 5);

        // Test 6: Negative -128 (0x80) -- CLAMPED to 127
        check(8'h80, 7'd127, 1'b1, 6);

        // Test 7: Positive 50 (0x32)
        check(8'h32, 7'd50, 1'b0, 7);

        // Test 8: Negative -50 (0xCE)
        check(8'hCE, 7'd50, 1'b1, 8);

        // Test 9: Positive 2 (0x02)
        check(8'h02, 7'd2, 1'b0, 9);

        // Test 10: Negative -2 (0xFE)
        check(8'hFE, 7'd2, 1'b1, 10);

        // Test 11: Positive 64 (0x40)
        check(8'h40, 7'd64, 1'b0, 11);

        // Test 12: Negative -64 (0xC0)
        check(8'hC0, 7'd64, 1'b1, 12);

        // Test 13: Positive 100 (0x64)
        check(8'h64, 7'd100, 1'b0, 13);

        // Test 14: Negative -100 (0x9C)
        check(8'h9C, 7'd100, 1'b1, 14);

        // Test 15: Positive 126 (0x7E)
        check(8'h7E, 7'd126, 1'b0, 15);

        // Test 16: Negative -126 (0x82)
        check(8'h82, 7'd126, 1'b1, 16);

        // Test 17: Positive 10 (0x0A)
        check(8'h0A, 7'd10, 1'b0, 17);

        // Test 18: Negative -10 (0xF6)
        check(8'hF6, 7'd10, 1'b1, 18);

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
