`timescale 1ns/1ps

module tb_sr_ff_enable;
    reg clk, rst, en, s, r;
    wire q;
    integer pass_count = 0;
    integer fail_count = 0;

    sr_ff_enable uut(.clk(clk), .rst(rst), .en(en), .s(s), .r(r), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input expected_q);
        begin
        @(posedge clk); #1;
        if (q === expected_q) begin
            pass_count = pass_count + 1;
            $display("[PASS] en=%b s=%b r=%b -> q=%b (expected %b)", en, s, r, q, expected_q);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] en=%b s=%b r=%b -> q=%b (expected %b)", en, s, r, q, expected_q);
        end
        end
    endtask

    initial begin
        // Initialize
        rst = 1; en = 0; s = 0; r = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, q should be 0
        if (q === 1'b0) begin pass_count = pass_count + 1; $display("[PASS] Reset: q=0"); end
        else begin fail_count = fail_count + 1; $display("[FAIL] Reset: q=%b expected 0", q); end

        // Release reset
        rst = 0;

        // Test 2: Enable off, set=1 -> hold (q stays 0)
        en = 0; s = 1; r = 0;
        check(1'b0);

        // Test 3: Enable on, set=1, reset=0 -> q=1
        en = 1; s = 1; r = 0;
        check(1'b1);

        // Test 4: Enable on, hold (s=0, r=0) -> q stays 1
        en = 1; s = 0; r = 0;
        check(1'b1);

        // Test 5: Enable on, reset=1, set=0 -> q=0
        en = 1; s = 0; r = 1;
        check(1'b0);

        // Test 6: Enable on, hold (s=0, r=0) -> q stays 0
        en = 1; s = 0; r = 0;
        check(1'b0);

        // Test 7: Enable on, set=1 -> q=1
        en = 1; s = 1; r = 0;
        check(1'b1);

        // Test 8: Enable on, s=1, r=1 -> hold (q stays 1)
        en = 1; s = 1; r = 1;
        check(1'b1);

        // Test 9: Enable off, r=1 -> hold (q stays 1)
        en = 0; s = 0; r = 1;
        check(1'b1);

        // Test 10: Enable on, r=1 -> q=0
        en = 1; s = 0; r = 1;
        check(1'b0);

        // Test 11: Enable on, s=1, r=1 -> hold (q stays 0)
        en = 1; s = 1; r = 1;
        check(1'b0);

        // Test 12: Enable on, set -> q=1
        en = 1; s = 1; r = 0;
        check(1'b1);

        // Test 13: Synchronous reset while en active
        rst = 1; en = 1; s = 1; r = 0;
        check(1'b0);

        // Test 14: Release reset, set again
        rst = 0; en = 1; s = 1; r = 0;
        check(1'b1);

        // Test 15: Disable enable, try to clear
        en = 0; s = 0; r = 1;
        check(1'b1);

        // Test 16: Re-enable, clear
        en = 1; s = 0; r = 1;
        check(1'b0);

        // Test 17: Set then immediate hold
        en = 1; s = 1; r = 0;
        check(1'b1);
        en = 1; s = 0; r = 0;
        check(1'b1);

        // Summary
        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
