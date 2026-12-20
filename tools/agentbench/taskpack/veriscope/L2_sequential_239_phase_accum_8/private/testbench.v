`timescale 1ns/1ps

module tb_phase_accum_8;

    reg clk, rst;
    reg [7:0] freq_word;
    wire [7:0] phase;

    phase_accum_8 uut(.clk(clk), .rst(rst), .freq_word(freq_word), .phase(phase));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_phase;
        input [255:0] msg;
        begin
            if (phase === exp_phase) begin
                $display("[PASS] %0s: phase=%0d", msg, phase);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: phase=%0d (exp %0d)", msg, phase, exp_phase);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; freq_word = 8'd0;
        #20;
        rst = 0;
        #1;
        check(8'd0, "after reset: phase=0");

        // ====== Test 1: freq_word=1, increment by 1 each cycle ======
        freq_word = 8'd1;

        @(posedge clk); #1;
        check(8'd1, "fw=1, cycle 1");

        @(posedge clk); #1;
        check(8'd2, "fw=1, cycle 2");

        @(posedge clk); #1;
        check(8'd3, "fw=1, cycle 3");

        @(posedge clk); #1;
        check(8'd4, "fw=1, cycle 4");

        @(posedge clk); #1;
        check(8'd5, "fw=1, cycle 5");

        // ====== Test 2: freq_word=64, quarter-cycle jumps ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 8'd64;

        @(posedge clk); #1;
        check(8'd64, "fw=64, cycle 1: quarter");

        @(posedge clk); #1;
        check(8'd128, "fw=64, cycle 2: half");

        @(posedge clk); #1;
        check(8'd192, "fw=64, cycle 3: three-quarter");

        @(posedge clk); #1;
        check(8'd0, "fw=64, cycle 4: full wrap to 0");

        @(posedge clk); #1;
        check(8'd64, "fw=64, cycle 5: quarter again");

        // ====== Test 3: freq_word=128, half-cycle jumps ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 8'd128;

        @(posedge clk); #1;
        check(8'd128, "fw=128, cycle 1: half");

        @(posedge clk); #1;
        check(8'd0, "fw=128, cycle 2: wrap to 0");

        @(posedge clk); #1;
        check(8'd128, "fw=128, cycle 3: half again");

        // ====== Test 4: freq_word=0, phase holds ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 8'd10;

        @(posedge clk); #1;
        check(8'd10, "fw=10, cycle 1");

        @(posedge clk); #1;
        check(8'd20, "fw=10, cycle 2");

        freq_word = 8'd0;
        @(posedge clk); #1;
        check(8'd20, "fw=0: phase holds at 20");

        @(posedge clk); #1;
        check(8'd20, "fw=0: phase still 20");

        // ====== Test 5: Dynamic freq_word change ======
        freq_word = 8'd50;
        @(posedge clk); #1;
        check(8'd70, "fw changed to 50: 20+50=70");

        freq_word = 8'd100;
        @(posedge clk); #1;
        check(8'd170, "fw changed to 100: 70+100=170");

        @(posedge clk); #1;
        check(8'd14, "fw=100: 170+100=270->14 (wrap)");

        // ====== Test 6: Wrap-around with freq_word=200 ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 8'd200;

        @(posedge clk); #1;
        check(8'd200, "fw=200, cycle 1");

        @(posedge clk); #1;
        check(8'd144, "fw=200, cycle 2: 200+200=400->144");

        @(posedge clk); #1;
        check(8'd88, "fw=200, cycle 3: 144+200=344->88");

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
