`timescale 1ns/1ps

module tb_bcd_correct_4bit;
    reg [4:0] binary_sum;
    wire [3:0] bcd_digit;
    wire carry_out;

    // Instantiate the module under test
    bcd_correct_4bit uut (
        .binary_sum(binary_sum),
        .bcd_digit(bcd_digit),
        .carry_out(carry_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [3:0] exp_digit;
        input exp_carry;
        input integer test_num;
        begin
            if (bcd_digit === exp_digit && carry_out === exp_carry) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: binary_sum=%0d bcd_digit=%0d carry_out=%b", test_num, binary_sum, bcd_digit, carry_out);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: binary_sum=%0d bcd_digit=%0d(exp %0d) carry_out=%b(exp %b)", test_num, binary_sum, bcd_digit, exp_digit, carry_out, exp_carry);
            end
        end
    endtask

    initial begin
        $display("Testing bcd_correct_4bit...");

        // Test 1: binary_sum=0 -> digit=0, carry=0
        binary_sum = 5'd0; #10; check(4'd0, 1'b0, 1);

        // Test 2: binary_sum=1 -> digit=1, carry=0
        binary_sum = 5'd1; #10; check(4'd1, 1'b0, 2);

        // Test 3: binary_sum=2 -> digit=2, carry=0
        binary_sum = 5'd2; #10; check(4'd2, 1'b0, 3);

        // Test 4: binary_sum=3 -> digit=3, carry=0
        binary_sum = 5'd3; #10; check(4'd3, 1'b0, 4);

        // Test 5: binary_sum=4 -> digit=4, carry=0
        binary_sum = 5'd4; #10; check(4'd4, 1'b0, 5);

        // Test 6: binary_sum=5 -> digit=5, carry=0
        binary_sum = 5'd5; #10; check(4'd5, 1'b0, 6);

        // Test 7: binary_sum=6 -> digit=6, carry=0
        binary_sum = 5'd6; #10; check(4'd6, 1'b0, 7);

        // Test 8: binary_sum=7 -> digit=7, carry=0
        binary_sum = 5'd7; #10; check(4'd7, 1'b0, 8);

        // Test 9: binary_sum=8 -> digit=8, carry=0
        binary_sum = 5'd8; #10; check(4'd8, 1'b0, 9);

        // Test 10: binary_sum=9 -> digit=9, carry=0
        binary_sum = 5'd9; #10; check(4'd9, 1'b0, 10);

        // Test 11: binary_sum=10 -> digit=0, carry=1
        binary_sum = 5'd10; #10; check(4'd0, 1'b1, 11);

        // Test 12: binary_sum=11 -> digit=1, carry=1
        binary_sum = 5'd11; #10; check(4'd1, 1'b1, 12);

        // Test 13: binary_sum=12 -> digit=2, carry=1
        binary_sum = 5'd12; #10; check(4'd2, 1'b1, 13);

        // Test 14: binary_sum=13 -> digit=3, carry=1
        binary_sum = 5'd13; #10; check(4'd3, 1'b1, 14);

        // Test 15: binary_sum=14 -> digit=4, carry=1
        binary_sum = 5'd14; #10; check(4'd4, 1'b1, 15);

        // Test 16: binary_sum=15 -> digit=5, carry=1
        binary_sum = 5'd15; #10; check(4'd5, 1'b1, 16);

        // Test 17: binary_sum=16 -> digit=6, carry=1
        binary_sum = 5'd16; #10; check(4'd6, 1'b1, 17);

        // Test 18: binary_sum=17 -> digit=7, carry=1
        binary_sum = 5'd17; #10; check(4'd7, 1'b1, 18);

        // Test 19: binary_sum=18 -> digit=8, carry=1
        binary_sum = 5'd18; #10; check(4'd8, 1'b1, 19);

        // Test 20: binary_sum=19 -> digit=9, carry=1
        binary_sum = 5'd19; #10; check(4'd9, 1'b1, 20);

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
