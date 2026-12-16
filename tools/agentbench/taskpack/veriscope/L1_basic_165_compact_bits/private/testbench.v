`timescale 1ns/1ps

module tb_compact_bits;
    reg [7:0] data;
    wire [3:0] result;

    compact_bits uut (
        .data(data),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] in_data;
        input [3:0] expected;
        begin
            test_num = test_num + 1;
            data = in_data; #10;
            if (result === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: compact(0x%02h) = 0x%01h", test_num, in_data, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: compact(0x%02h) = 0x%01h, expected 0x%01h", test_num, in_data, result, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Compact Bits...");

        // Test 1: All zeros
        check(8'h00, 4'h0);

        // Test 2: All ones
        check(8'hFF, 4'hF);

        // Test 3: Only odd bits set (10101010)
        check(8'hAA, 4'h0);

        // Test 4: Only even bits set (01010101)
        check(8'h55, 4'hF);

        // Test 5: Only bit 0 set
        check(8'h01, 4'h1);

        // Test 6: Only bit 2 set
        check(8'h04, 4'h2);

        // Test 7: Only bit 4 set
        check(8'h10, 4'h4);

        // Test 8: Only bit 6 set
        check(8'h40, 4'h8);

        // Test 9: Bits 6 and 2 set (01000100)
        check(8'h44, 4'hA);

        // Test 10: Bits 4 and 0 set (00010001)
        check(8'h11, 4'h5);

        // Test 11: Upper nibble all ones (11110000)
        check(8'hF0, 4'hC);

        // Test 12: Lower nibble all ones (00001111)
        check(8'h0F, 4'h3);

        // Test 13: 0xCC = 11001100
        check(8'hCC, 4'hA);

        // Test 14: 0x33 = 00110011
        check(8'h33, 4'h5);

        // Test 15: 0xDE = 11011110
        check(8'hDE, 4'hE);

        // Test 16: 0xAB = 10101011
        check(8'hAB, 4'h1);

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end
endmodule
