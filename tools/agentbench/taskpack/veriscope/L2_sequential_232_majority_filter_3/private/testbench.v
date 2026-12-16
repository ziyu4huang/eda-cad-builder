`timescale 1ns/1ps

module tb_majority_filter_3;

    reg clk, rst;
    reg data_in;
    wire data_out;

    majority_filter_3 uut(.clk(clk), .rst(rst), .data_in(data_in),
                          .data_out(data_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_out;
        input [255:0] msg;
        begin
            if (data_out === exp_out) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%b, expected %b", msg, data_out, exp_out);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 0;
        #20;
        rst = 0;

        // sr=000 after reset
        #10;
        check(1'b0, "sr=000 after reset: data_out=0");

        // ====== Test 1: Fill shift register with 1s ======
        // Shift in 1: sr=001
        data_in = 1;
        #10;
        check(1'b0, "sr=001: majority=0");

        // Shift in 1: sr=011
        #10;
        check(1'b1, "sr=011: majority=1");

        // Shift in 1: sr=111
        #10;
        check(1'b1, "sr=111: majority=1");

        // ====== Test 2: Single glitch (one 0 in stream of 1s) ======
        // Shift in 0: sr=110
        data_in = 0;
        #10;
        check(1'b1, "sr=110: glitch filtered, majority=1");

        // Shift in 1: sr=101
        data_in = 1;
        #10;
        check(1'b1, "sr=101: majority=1");

        // Shift in 1: sr=011
        #10;
        check(1'b1, "sr=011: majority=1, glitch fully gone");

        // ====== Test 3: Transition from 1 to 0 ======
        // sr=111 first
        #10;
        // sr=111
        check(1'b1, "sr=111: all ones");

        data_in = 0;
        #10;
        // sr=110
        check(1'b1, "sr=110: majority still 1 (1 zero)");

        #10;
        // sr=100
        check(1'b0, "sr=100: majority=0 (2 zeros)");

        #10;
        // sr=000
        check(1'b0, "sr=000: majority=0 (all zeros)");

        // ====== Test 4: Transition from 0 to 1 ======
        data_in = 1;
        #10;
        // sr=001
        check(1'b0, "sr=001: majority=0 (1 one)");

        #10;
        // sr=011
        check(1'b1, "sr=011: majority=1 (2 ones)");

        #10;
        // sr=111
        check(1'b1, "sr=111: majority=1 (all ones)");

        // ====== Test 5: Alternating input (1,0,1,0,...) ======
        data_in = 0;
        #10;
        // sr=110
        check(1'b1, "alternating: sr=110 majority=1");

        data_in = 1;
        #10;
        // sr=101
        check(1'b1, "alternating: sr=101 majority=1");

        data_in = 0;
        #10;
        // sr=010
        check(1'b0, "alternating: sr=010 majority=0");

        data_in = 1;
        #10;
        // sr=101
        check(1'b1, "alternating: sr=101 majority=1");

        data_in = 0;
        #10;
        // sr=010
        check(1'b0, "alternating: sr=010 majority=0");

        // ====== Test 6: Two-cycle glitch ======
        // Start with all 0s
        data_in = 0;
        #10; #10;
        // sr=000
        check(1'b0, "sr=000: baseline low");

        // Two 1s then back to 0
        data_in = 1;
        #10;
        // sr=001
        check(1'b0, "2-cycle glitch: sr=001 majority=0");

        #10;
        // sr=011
        check(1'b1, "2-cycle glitch: sr=011 majority=1");

        data_in = 0;
        #10;
        // sr=110
        check(1'b1, "2-cycle glitch: sr=110 majority=1");

        #10;
        // sr=100
        check(1'b0, "2-cycle glitch: sr=100 majority=0");

        #10;
        // sr=000
        check(1'b0, "2-cycle glitch: sr=000 back to 0");

        // ====== Test 7: Reset mid-operation ======
        data_in = 1;
        #10; #10; #10;
        // sr=111
        check(1'b1, "sr=111 before reset");

        rst = 1;
        #10;
        rst = 0;
        check(1'b0, "sr=000 after reset: data_out=0");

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
