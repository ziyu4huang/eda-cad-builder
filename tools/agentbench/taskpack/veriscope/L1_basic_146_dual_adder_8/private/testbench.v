`timescale 1ns/1ps

module tb_dual_adder_8;
    reg [7:0] a1, b1, a2, b2;
    wire [8:0] sum1, sum2;

    dual_adder_8 uut (
        .a1(a1),
        .b1(b1),
        .a2(a2),
        .b2(b2),
        .sum1(sum1),
        .sum2(sum2)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    reg [8:0] exp_sum1, exp_sum2;

    task check;
        input [7:0] ta1, tb1, ta2, tb2;
        input integer test_num;
        begin
            a1 = ta1; b1 = tb1; a2 = ta2; b2 = tb2;
            #10;
            exp_sum1 = {1'b0, ta1} + {1'b0, tb1};
            exp_sum2 = {1'b0, ta2} + {1'b0, tb2};
            if (sum1 === exp_sum1 && sum2 === exp_sum2) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: a1=%0d b1=%0d a2=%0d b2=%0d -> sum1=%0d (exp %0d), sum2=%0d (exp %0d)",
                         test_num, ta1, tb1, ta2, tb2, sum1, exp_sum1, sum2, exp_sum2);
            end
        end
    endtask

    initial begin
        $display("Testing dual_adder_8...");

        // Test 1: All zeros
        check(8'd0, 8'd0, 8'd0, 8'd0, 1);

        // Test 2: All ones (max values)
        check(8'd255, 8'd255, 8'd255, 8'd255, 2);

        // Test 3: Carry on adder 1 only
        check(8'd255, 8'd1, 8'd0, 8'd0, 3);

        // Test 4: Carry on adder 2 only
        check(8'd0, 8'd0, 8'd255, 8'd1, 4);

        // Test 5: Carry on both adders
        check(8'd200, 8'd100, 8'd128, 8'd128, 5);

        // Test 6: No carry on either
        check(8'd100, 8'd50, 8'd30, 8'd20, 6);

        // Test 7: One operand zero for each adder
        check(8'd0, 8'd137, 8'd42, 8'd0, 7);

        // Test 8: Symmetric inputs
        check(8'd128, 8'd128, 8'd64, 8'd64, 8);

        // Test 9: Independence check - same a1,b1, different a2,b2
        check(8'd100, 8'd50, 8'd200, 8'd55, 9);

        // Test 10: Independence check - same a1,b1, different a2,b2 (part 2)
        check(8'd100, 8'd50, 8'd10, 8'd5, 10);

        // Test 11: Independence check - different a1,b1, same a2,b2
        check(8'd1, 8'd1, 8'd99, 8'd99, 11);

        // Test 12: Independence check - different a1,b1, same a2,b2 (part 2)
        check(8'd250, 8'd250, 8'd99, 8'd99, 12);

        // Test 13: Powers of two
        check(8'd1, 8'd2, 8'd4, 8'd8, 13);

        // Test 14: Max + 0
        check(8'd255, 8'd0, 8'd0, 8'd255, 14);

        // Test 15: Alternating bit patterns
        check(8'hAA, 8'h55, 8'h55, 8'hAA, 15);

        // Test 16: Random-like values
        check(8'd73, 8'd182, 8'd219, 8'd37, 16);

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
