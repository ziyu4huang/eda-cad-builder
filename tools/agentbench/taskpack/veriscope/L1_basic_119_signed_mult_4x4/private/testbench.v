`timescale 1ns/1ps

module tb_signed_mult_4x4;
    reg [3:0] a, b;
    wire [7:0] product;

    signed_mult_4x4 uut (.a(a), .b(b), .product(product));

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i, j;
    reg signed [3:0] sa, sb;
    reg signed [7:0] expected;

    task check;
        input [3:0] ta;
        input [3:0] tb;
        input [7:0] exp;
        begin
            test_num = test_num + 1;
            a = ta; b = tb; #10;
            if (product === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0d * %0d = %0d, expected %0d",
                         test_num, $signed(ta), $signed(tb), $signed(product), $signed(exp));
            end
        end
    endtask

    initial begin
        $display("Testing 4x4 Signed Multiplier...");

        // Zero cases
        check(4'd0, 4'd0, 8'd0);      // 0 * 0 = 0
        check(4'd0, 4'd7, 8'd0);      // 0 * 7 = 0
        check(4'd7, 4'd0, 8'd0);      // 7 * 0 = 0

        // Positive * Positive
        check(4'd1, 4'd1, 8'd1);      // 1 * 1 = 1
        check(4'd3, 4'd2, 8'd6);      // 3 * 2 = 6
        check(4'd7, 4'd7, 8'd49);     // 7 * 7 = 49
        check(4'd5, 4'd3, 8'd15);     // 5 * 3 = 15
        check(4'd4, 4'd4, 8'd16);     // 4 * 4 = 16

        // Negative * Positive
        check(4'hF, 4'd1, 8'hFF);     // -1 * 1 = -1
        check(4'hF, 4'd7, 8'hF9);     // -1 * 7 = -7
        check(4'hE, 4'd3, 8'hFA);     // -2 * 3 = -6
        check(4'h8, 4'd1, 8'hF8);     // -8 * 1 = -8

        // Positive * Negative
        check(4'd1, 4'hF, 8'hFF);     // 1 * -1 = -1
        check(4'd7, 4'hF, 8'hF9);     // 7 * -1 = -7
        check(4'd3, 4'hE, 8'hFA);     // 3 * -2 = -6

        // Negative * Negative
        check(4'hF, 4'hF, 8'd1);      // -1 * -1 = 1
        check(4'hE, 4'hE, 8'd4);      // -2 * -2 = 4
        check(4'h8, 4'h8, 8'd64);     // -8 * -8 = 64
        check(4'hF, 4'hE, 8'd2);      // -1 * -2 = 2
        check(4'h9, 4'hF, 8'd7);      // -7 * -1 = 7

        // Exhaustive spot checks
        check(4'd6, 4'hD, 8'hEE);     // 6 * -3 = -18
        check(4'hC, 4'd5, 8'hEC);     // -4 * 5 = -20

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
