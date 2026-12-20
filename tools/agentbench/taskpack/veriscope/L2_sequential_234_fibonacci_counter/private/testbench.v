`timescale 1ns/1ps

module tb_fibonacci_counter;

    reg clk, rst, enable;
    wire [7:0] fib_val;
    wire overflow;

    fibonacci_counter uut(.clk(clk), .rst(rst), .enable(enable),
                          .fib_val(fib_val), .overflow(overflow));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_val;
        input exp_overflow;
        input [255:0] msg;
        begin
            if (fib_val === exp_val && overflow === exp_overflow) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: fib_val=%0d (exp %0d), overflow=%b (exp %b)",
                         msg, fib_val, exp_val, overflow, exp_overflow);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; enable = 0;
        #20;
        rst = 0;

        // After reset: current=1, prev=0, overflow=0
        #10;
        check(8'd1, 1'b0, "after reset: fib_val=1");

        // ====== Test 1: Enable and verify Fibonacci sequence ======
        enable = 1;

        // Cycle 1: next=0+1=1, prev<=1, current<=1
        #10;
        check(8'd1, 1'b0, "fib=1 (second 1)");

        // Cycle 2: next=1+1=2
        #10;
        check(8'd2, 1'b0, "fib=2");

        // Cycle 3: next=1+2=3
        #10;
        check(8'd3, 1'b0, "fib=3");

        // Cycle 4: next=2+3=5
        #10;
        check(8'd5, 1'b0, "fib=5");

        // Cycle 5: next=3+5=8
        #10;
        check(8'd8, 1'b0, "fib=8");

        // Cycle 6: next=5+8=13
        #10;
        check(8'd13, 1'b0, "fib=13");

        // Cycle 7: next=8+13=21
        #10;
        check(8'd21, 1'b0, "fib=21");

        // Cycle 8: next=13+21=34
        #10;
        check(8'd34, 1'b0, "fib=34");

        // Cycle 9: next=21+34=55
        #10;
        check(8'd55, 1'b0, "fib=55");

        // Cycle 10: next=34+55=89
        #10;
        check(8'd89, 1'b0, "fib=89");

        // Cycle 11: next=55+89=144
        #10;
        check(8'd144, 1'b0, "fib=144");

        // Cycle 12: next=89+144=233
        #10;
        check(8'd233, 1'b0, "fib=233");

        // Cycle 13: next=144+233=377 > 255, overflow!
        #10;
        check(8'd233, 1'b1, "overflow: 144+233=377 > 255, fib_val holds at 233");

        // ====== Test 2: Counter stops after overflow ======
        #10;
        check(8'd233, 1'b1, "overflow holds: fib_val=233");

        #10;
        check(8'd233, 1'b1, "overflow still holds");

        // ====== Test 3: Disable enable (should not matter after overflow) ======
        enable = 0;
        #10;
        check(8'd233, 1'b1, "enable=0 after overflow: no change");

        // ====== Test 4: Reset clears overflow ======
        rst = 1;
        #10;
        rst = 0;
        check(8'd1, 1'b0, "reset clears overflow: fib_val=1");

        // ====== Test 5: Enable/disable mid-sequence ======
        enable = 1;
        #10;
        check(8'd1, 1'b0, "re-enabled: fib=1");

        #10;
        check(8'd2, 1'b0, "fib=2");

        #10;
        check(8'd3, 1'b0, "fib=3");

        // Disable
        enable = 0;
        #10;
        check(8'd3, 1'b0, "enable=0: fib_val holds at 3");

        #10;
        check(8'd3, 1'b0, "enable=0: fib_val still 3");

        // Re-enable
        enable = 1;
        #10;
        check(8'd5, 1'b0, "re-enabled: fib=5 (continues from 2+3)");

        #10;
        check(8'd8, 1'b0, "fib=8 (continues correctly)");

        // ====== Test 6: Reset mid-sequence ======
        rst = 1;
        #10;
        rst = 0;
        enable = 1;
        check(8'd1, 1'b0, "reset mid-sequence: fib=1");

        #10;
        check(8'd1, 1'b0, "after mid-reset: fib=1");

        #10;
        check(8'd2, 1'b0, "after mid-reset: fib=2");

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
