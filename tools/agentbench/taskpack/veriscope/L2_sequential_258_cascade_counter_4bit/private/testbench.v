`timescale 1ns/1ps

module tb_cascade_counter_4bit;

    reg clk, rst, enable, carry_in;
    wire [3:0] count;
    wire carry_out;

    cascade_counter_4bit uut(.clk(clk), .rst(rst), .enable(enable),
                              .carry_in(carry_in), .count(count),
                              .carry_out(carry_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    task check;
        input [3:0] exp_count;
        input exp_carry;
        input [255:0] msg;
        begin
            if (count === exp_count && carry_out === exp_carry) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d(exp %0d) carry_out=%b(exp %b)",
                         msg, count, exp_count, carry_out, exp_carry);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0; carry_in = 0;
        #20;
        rst = 0;

        #10;
        check(4'd0, 1'b0, "initial: count=0, carry_out=0");

        // ====== Test 1: Count with enable=1, carry_in=1 ======
        enable = 1; carry_in = 1;

        // Count from 0 to 14
        for (i = 1; i <= 14; i = i + 1) begin
            #10;
        end
        check(4'd14, 1'b0, "counted to 14, carry_out=0");

        // Count to 15 -> carry_out=1
        #10;
        check(4'd15, 1'b1, "count=15, carry_out=1");

        // Wrap to 0 -> carry_out=0
        #10;
        check(4'd0, 1'b0, "wrap to 0, carry_out=0");

        // Count a few more
        #10;
        check(4'd1, 1'b0, "count=1");
        #10;
        check(4'd2, 1'b0, "count=2");

        // ====== Test 2: enable=0 holds count ======
        enable = 0;
        #10;
        check(4'd2, 1'b0, "enable=0: count holds at 2");
        #10;
        check(4'd2, 1'b0, "enable=0: still 2");

        // Re-enable
        enable = 1;
        #10;
        check(4'd3, 1'b0, "re-enabled: count=3");

        // ====== Test 3: carry_in=0 holds count ======
        carry_in = 0;
        #10;
        check(4'd3, 1'b0, "carry_in=0: count holds at 3");
        #10;
        check(4'd3, 1'b0, "carry_in=0: still 3");

        // Re-assert carry_in
        carry_in = 1;
        #10;
        check(4'd4, 1'b0, "carry_in=1: count=4");

        // ====== Test 4: carry_in toggling (simulating cascaded lower counter) ======
        // carry_in goes high every other cycle
        carry_in = 0;
        #10;
        check(4'd4, 1'b0, "carry_in=0: hold at 4");

        carry_in = 1;
        #10;
        check(4'd5, 1'b0, "carry_in=1: count=5");

        carry_in = 0;
        #10;
        check(4'd5, 1'b0, "carry_in=0: hold at 5");

        carry_in = 1;
        #10;
        check(4'd6, 1'b0, "carry_in=1: count=6");

        // ====== Test 5: Force count near overflow to test carry_out ======
        rst = 1;
        #10;
        rst = 0;
        enable = 1; carry_in = 1;

        // Count to 15
        for (i = 0; i < 15; i = i + 1) begin
            #10;
        end
        check(4'd15, 1'b1, "test5: count=15, carry_out=1");

        // carry_out should clear when carry_in goes low at count=15
        carry_in = 0;
        // Combinational: carry_out = (15==15) && 1 && 0 = 0, count holds
        #10;
        check(4'd15, 1'b0, "count=15 carry_in=0: carry_out=0, no increment");

        // carry_in back to 1: carry_out=1, count wraps
        carry_in = 1;
        #10;
        check(4'd0, 1'b0, "wrapped to 0: carry_out=0");

        // ====== Test 6: Reset mid-count ======
        #10; #10; #10;
        check(4'd3, 1'b0, "counted to 3");

        rst = 1;
        #10;
        check(4'd0, 1'b0, "reset: count=0");
        rst = 0;

        #10;
        check(4'd1, 1'b0, "after reset: counting from 1");

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
