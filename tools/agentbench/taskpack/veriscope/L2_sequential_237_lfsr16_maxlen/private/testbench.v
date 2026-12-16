`timescale 1ns/1ps

module tb_lfsr16_maxlen;

    reg clk, rst;
    wire [15:0] q;

    lfsr16_maxlen uut(.clk(clk), .rst(rst), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [15:0] exp_q;
        input [255:0] msg;
        begin
            if (q === exp_q) begin
                $display("[PASS] %0s: q=0x%04h", msg, q);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: q=0x%04h (exp 0x%04h)", msg, q, exp_q);
                fail_count = fail_count + 1;
            end
        end
    endtask

    reg [15:0] prev_values [0:24];
    integer i, j;
    reg duplicate_found;

    initial begin
        // ====== Reset ======
        rst = 1;
        #20;
        rst = 0;

        #1;
        check(16'h0001, "after reset: seed value");

        // ====== Test 1: Verify specific sequence values ======
        // Traced values using feedback = q[15]^q[14]^q[12]^q[3], left-shift
        // q_next = {q[14:0], feedback}
        @(posedge clk); #1;
        check(16'h0002, "cycle 1");

        @(posedge clk); #1;
        check(16'h0004, "cycle 2");

        @(posedge clk); #1;
        check(16'h0008, "cycle 3");

        @(posedge clk); #1;
        check(16'h0011, "cycle 4");

        @(posedge clk); #1;
        check(16'h0022, "cycle 5");

        @(posedge clk); #1;
        check(16'h0044, "cycle 6");

        @(posedge clk); #1;
        check(16'h0088, "cycle 7");

        @(posedge clk); #1;
        check(16'h0111, "cycle 8");

        @(posedge clk); #1;
        check(16'h0222, "cycle 9");

        @(posedge clk); #1;
        check(16'h0444, "cycle 10");

        @(posedge clk); #1;
        check(16'h0888, "cycle 11");

        @(posedge clk); #1;
        check(16'h1111, "cycle 12");

        @(posedge clk); #1;
        check(16'h2222, "cycle 13");

        @(posedge clk); #1;
        check(16'h4444, "cycle 14");

        @(posedge clk); #1;
        check(16'h8889, "cycle 15");

        @(posedge clk); #1;
        check(16'h1112, "cycle 16");

        @(posedge clk); #1;
        check(16'h2224, "cycle 17");

        @(posedge clk); #1;
        check(16'h4448, "cycle 18");

        @(posedge clk); #1;
        check(16'h8890, "cycle 19");

        @(posedge clk); #1;
        check(16'h1121, "cycle 20");

        // ====== Test 2: Verify non-zero (LFSR should never reach 0) ======
        if (q !== 16'h0000) begin
            $display("[PASS] LFSR value is non-zero after 20 cycles");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] LFSR reached zero (lock-up state)");
            fail_count = fail_count + 1;
        end

        // ====== Test 3: Reset and verify re-seeding ======
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check(16'h0001, "re-seed after reset");

        @(posedge clk); #1;
        check(16'h0002, "cycle 1 after re-seed");

        @(posedge clk); #1;
        check(16'h0004, "cycle 2 after re-seed");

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
