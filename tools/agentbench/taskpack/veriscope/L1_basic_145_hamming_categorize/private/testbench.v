`timescale 1ns/1ps

module tb_hamming_categorize;
    reg [7:0] data;
    wire [3:0] count;
    wire is_zero, is_one_hot, is_all_ones;

    hamming_categorize uut (
        .data(data),
        .count(count),
        .is_zero(is_zero),
        .is_one_hot(is_one_hot),
        .is_all_ones(is_all_ones)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] in_data;
        input [3:0] exp_count;
        input exp_zero, exp_onehot, exp_allones;
        begin
            test_num = test_num + 1;
            data = in_data; #10;
            if (count === exp_count && is_zero === exp_zero &&
                is_one_hot === exp_onehot && is_all_ones === exp_allones) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: data=0x%02h count=%0d zero=%b onehot=%b allones=%b",
                         test_num, in_data, count, is_zero, is_one_hot, is_all_ones);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=0x%02h count=%0d(exp %0d) zero=%b(exp %b) onehot=%b(exp %b) allones=%b(exp %b)",
                         test_num, in_data, count, exp_count, is_zero, exp_zero, is_one_hot, exp_onehot, is_all_ones, exp_allones);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Hamming Weight Categorizer...");

        //               data    cnt  zero onehot allones
        check(8'h00,     4'd0,  1'b1, 1'b0, 1'b0);  // all zeros
        check(8'h01,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit: LSB
        check(8'h02,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h04,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h08,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h10,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h20,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h40,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit
        check(8'h80,     4'd1,  1'b0, 1'b1, 1'b0);  // single bit: MSB
        check(8'h03,     4'd2,  1'b0, 1'b0, 1'b0);  // 2 bits
        check(8'h05,     4'd2,  1'b0, 1'b0, 1'b0);  // 2 bits non-adjacent
        check(8'h0F,     4'd4,  1'b0, 1'b0, 1'b0);  // lower nibble
        check(8'hF0,     4'd4,  1'b0, 1'b0, 1'b0);  // upper nibble
        check(8'hA5,     4'd4,  1'b0, 1'b0, 1'b0);  // 10100101
        check(8'h5A,     4'd4,  1'b0, 1'b0, 1'b0);  // 01011010
        check(8'hAA,     4'd4,  1'b0, 1'b0, 1'b0);  // alternating 10
        check(8'h55,     4'd4,  1'b0, 1'b0, 1'b0);  // alternating 01
        check(8'h7F,     4'd7,  1'b0, 1'b0, 1'b0);  // 7 bits
        check(8'hFE,     4'd7,  1'b0, 1'b0, 1'b0);  // 7 bits
        check(8'hFF,     4'd8,  1'b0, 1'b0, 1'b1);  // all ones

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
