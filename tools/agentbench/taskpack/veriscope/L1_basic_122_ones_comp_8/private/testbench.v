`timescale 1ns/1ps

module tb_ones_comp_8;
    reg [7:0] in_val;
    wire [7:0] out_val;

    // Instantiate the module under test
    ones_comp_8 uut (
        .in_val(in_val),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] input_v;
        input [7:0] expected;
        begin
            test_num = test_num + 1;
            in_val = input_v;
            #10;
            if (out_val === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: ~%h = %h", test_num, input_v, out_val);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: ~%h = %h (expected %h)", test_num, input_v, out_val, expected);
            end
        end
    endtask

    initial begin
        $display("Testing ones_comp_8...");

        // Boundary values
        check(8'h00, 8'hFF);  // Test 1: all zeros -> all ones
        check(8'hFF, 8'h00);  // Test 2: all ones -> all zeros

        // Alternating bit patterns
        check(8'hAA, 8'h55);  // Test 3: 10101010 -> 01010101
        check(8'h55, 8'hAA);  // Test 4: 01010101 -> 10101010

        // Nibble patterns
        check(8'h0F, 8'hF0);  // Test 5: low nibble set
        check(8'hF0, 8'h0F);  // Test 6: high nibble set

        // Single bit set (walking ones)
        check(8'h01, 8'hFE);  // Test 7: bit 0
        check(8'h02, 8'hFD);  // Test 8: bit 1
        check(8'h04, 8'hFB);  // Test 9: bit 2
        check(8'h08, 8'hF7);  // Test 10: bit 3
        check(8'h10, 8'hEF);  // Test 11: bit 4
        check(8'h20, 8'hDF);  // Test 12: bit 5
        check(8'h40, 8'hBF);  // Test 13: bit 6
        check(8'h80, 8'h7F);  // Test 14: bit 7

        // Single bit clear (walking zeros)
        check(8'hFE, 8'h01);  // Test 15: bit 0 clear
        check(8'h7F, 8'h80);  // Test 16: bit 7 clear

        // Miscellaneous patterns
        check(8'hA5, 8'h5A);  // Test 17: mixed pattern
        check(8'h3C, 8'hC3);  // Test 18: 00111100 -> 11000011
        check(8'hC3, 8'h3C);  // Test 19: inverse of test 18
        check(8'h69, 8'h96);  // Test 20: 01101001 -> 10010110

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
