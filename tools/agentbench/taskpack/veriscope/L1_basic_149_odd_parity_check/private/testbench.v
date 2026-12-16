`timescale 1ns/1ps

module tb_odd_parity_check;
    reg [8:0] data_with_parity;
    wire error;

    odd_parity_check uut (
        .data_with_parity(data_with_parity),
        .error(error)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [8:0] din;
        input exp_err;
        input integer test_num;
        begin
            data_with_parity = din;
            #10;
            if (error === exp_err) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data_with_parity=9'b%b -> error=%b (expected %b)",
                         test_num, din, error, exp_err);
            end
        end
    endtask

    initial begin
        $display("Testing odd_parity_check...");

        // Test 1: All zeros -- 0 ones (even) -> error=1
        check(9'b000000000, 1'b1, 1);

        // Test 2: All ones -- 9 ones (odd) -> error=0
        check(9'b111111111, 1'b0, 2);

        // Test 3: Single 1 in LSB -- 1 one (odd) -> error=0
        check(9'b000000001, 1'b0, 3);

        // Test 4: Single 1 in MSB -- 1 one (odd) -> error=0
        check(9'b100000000, 1'b0, 4);

        // Test 5: Two 1s (even) -> error=1
        check(9'b000000011, 1'b1, 5);

        // Test 6: Three 1s (odd) -> error=0
        check(9'b000000111, 1'b0, 6);

        // Test 7: Four 1s (even) -> error=1
        check(9'b000001111, 1'b1, 7);

        // Test 8: Five 1s (odd) -> error=0
        check(9'b000011111, 1'b0, 8);

        // Test 9: Valid odd parity word (data=8'hB5=10110101, 5 ones, parity=0 -> 5 odd -> error=0)
        check(9'b010110101, 1'b0, 9);

        // Test 10: Invalid word (data=8'hB5=10110101, 5 ones, parity=1 -> 6 even -> error=1)
        check(9'b110110101, 1'b1, 10);

        // Test 11: Valid word (data=8'hFF=11111111, 8 ones, parity=1 -> 9 odd -> error=0)
        check(9'b111111111, 1'b0, 11);

        // Test 12: Invalid word (data=8'hFF=11111111, 8 ones, parity=0 -> 8 even -> error=1)
        check(9'b011111111, 1'b1, 12);

        // Test 13: Valid word (data=8'h00=00000000, 0 ones, parity=1 -> 1 odd -> error=0)
        check(9'b100000000, 1'b0, 13);

        // Test 14: Alternating pattern 101010101 -- 5 ones (odd) -> error=0
        check(9'b101010101, 1'b0, 14);

        // Test 15: Alternating pattern 010101010 -- 4 ones (even) -> error=1
        check(9'b010101010, 1'b1, 15);

        // Test 16: data=8'h3C=00111100 (4 ones), parity=1 -> 5 odd -> error=0
        check(9'b100111100, 1'b0, 16);

        // Test 17: data=8'h3C=00111100 (4 ones), parity=0 -> 4 even -> error=1
        check(9'b000111100, 1'b1, 17);

        // Test 18: Single bit in middle -- 1 one (odd) -> error=0
        check(9'b000010000, 1'b0, 18);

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
