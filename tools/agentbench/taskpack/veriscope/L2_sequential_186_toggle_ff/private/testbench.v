`timescale 1ns/1ps

module tb_toggle_ff;
    reg clk, rst, t;
    wire q;
    integer pass_count = 0;
    integer fail_count = 0;

    toggle_ff uut(.clk(clk), .rst(rst), .t(t), .q(q));

    initial clk = 0;
    always #5 clk = ~clk;

    task check(input expected_q);
        begin
        @(posedge clk); #1;
        if (q === expected_q) begin
            pass_count = pass_count + 1;
            $display("[PASS] t=%b -> q=%b (expected %b)", t, q, expected_q);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] t=%b -> q=%b (expected %b)", t, q, expected_q);
        end
        end
    endtask

    initial begin
        // Initialize and reset
        rst = 1; t = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: After reset, q=0
        if (q === 1'b0) begin pass_count = pass_count + 1; $display("[PASS] Reset: q=0"); end
        else begin fail_count = fail_count + 1; $display("[FAIL] Reset: q=%b expected 0", q); end

        // Release reset
        rst = 0;

        // Test 2: t=0, hold -> q=0
        t = 0;
        check(1'b0);

        // Test 3: t=1, toggle -> q=1
        t = 1;
        check(1'b1);

        // Test 4: t=1, toggle -> q=0
        t = 1;
        check(1'b0);

        // Test 5: t=1, toggle -> q=1
        t = 1;
        check(1'b1);

        // Test 6: t=0, hold -> q=1
        t = 0;
        check(1'b1);

        // Test 7: t=0, hold -> q=1
        t = 0;
        check(1'b1);

        // Test 8: t=1, toggle -> q=0
        t = 1;
        check(1'b0);

        // Test 9: t=1, toggle -> q=1
        t = 1;
        check(1'b1);

        // Test 10: t=1, toggle -> q=0
        t = 1;
        check(1'b0);

        // Test 11: t=0, hold -> q=0
        t = 0;
        check(1'b0);

        // Test 12: t=1, toggle -> q=1
        t = 1;
        check(1'b1);

        // Test 13: Synchronous reset while q=1
        rst = 1; t = 1;
        check(1'b0);

        // Test 14: Release reset, toggle
        rst = 0; t = 1;
        check(1'b1);

        // Test 15: Toggle again
        t = 1;
        check(1'b0);

        // Summary
        $display("Results: %0d passed, %0d failed", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
