`timescale 1ns/1ps

module tb_decade_counter_4bit;

    reg clk, rst, enable;
    wire [3:0] count;
    wire carry;

    decade_counter_4bit uut(.clk(clk), .rst(rst), .enable(enable),
                             .count(count), .carry(carry));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [3:0] exp_count;
        input exp_carry;
        input [255:0] msg;
        begin
            if (count === exp_count && carry === exp_carry) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d (exp %0d), carry=%b (exp %b)",
                         msg, count, exp_count, carry, exp_carry);
                fail_count = fail_count + 1;
            end
        end
    endtask

    integer i;

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0;
        #20;
        rst = 0;
        #10;
        check(4'd0, 1'b0, "after reset: count=0, carry=0");

        // ====== Test 1: Count 0 through 9, first pass ======
        enable = 1;
        for (i = 1; i <= 9; i = i + 1) begin
            #10;
            check(i[3:0], 1'b0, "count up");
        end

        // At count=9, next cycle wraps to 0 with carry
        #10;
        check(4'd0, 1'b1, "wrap 9->0: carry=1");

        // ====== Test 2: Carry clears on next cycle ======
        #10;
        check(4'd1, 1'b0, "count=1: carry=0");

        // ====== Test 3: Count through second pass ======
        for (i = 2; i <= 9; i = i + 1) begin
            #10;
            check(i[3:0], 1'b0, "count up second pass");
        end

        // Wrap again
        #10;
        check(4'd0, 1'b1, "wrap 9->0 second time: carry=1");

        // ====== Test 4: Third pass to verify ======
        #10;
        check(4'd1, 1'b0, "third pass: count=1");

        for (i = 2; i <= 9; i = i + 1) begin
            #10;
            check(i[3:0], 1'b0, "count up third pass");
        end

        #10;
        check(4'd0, 1'b1, "wrap 9->0 third time: carry=1");

        // ====== Test 5: Disable enable ======
        enable = 0;
        #10;
        check(4'd0, 1'b0, "enable=0: count holds at 0, carry=0");

        #10;
        check(4'd0, 1'b0, "enable=0: still holds");

        // ====== Test 6: Re-enable ======
        enable = 1;
        #10;
        check(4'd1, 1'b0, "re-enabled: count=1");

        #10;
        check(4'd2, 1'b0, "count=2");

        // ====== Test 7: Disable at count=2, carry should be 0 ======
        enable = 0;
        #10;
        check(4'd2, 1'b0, "enable=0 at count=2: holds, carry=0");

        // ====== Test 8: Reset from arbitrary count ======
        enable = 1;
        #10;
        check(4'd3, 1'b0, "count=3");

        rst = 1;
        #10;
        rst = 0;
        check(4'd0, 1'b0, "reset from count=3: count=0, carry=0");

        #10;
        check(4'd1, 1'b0, "after reset: count=1");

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
