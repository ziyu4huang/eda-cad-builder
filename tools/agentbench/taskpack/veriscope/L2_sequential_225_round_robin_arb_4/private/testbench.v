`timescale 1ns/1ps

module tb_round_robin_arb_4;

    reg clk, rst;
    reg [3:0] req;
    wire [3:0] grant;

    round_robin_arb_4 uut(.clk(clk), .rst(rst), .req(req), .grant(grant));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; req = 4'b0000;
        #20;
        rst = 0;

        // After reset, grant should be 0
        #10;
        if (grant === 4'b0000) begin
            $display("[PASS] grant=0000 after reset with no requests");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b after reset, expected 0000", grant);
            fail_count = fail_count + 1;
        end

        // Single request from requester 0
        req = 4'b0001;
        #10;
        if (grant === 4'b0001) begin
            $display("[PASS] grant=0001 for req=0001 (single req 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0001", grant);
            fail_count = fail_count + 1;
        end

        // All 4 requesting: after granting 0, priority starts at 1, so grant 1
        req = 4'b1111;
        #10;
        if (grant === 4'b0010) begin
            $display("[PASS] grant=0010 for req=1111 (round-robin after 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0010", grant);
            fail_count = fail_count + 1;
        end

        // All 4 requesting: after granting 1, priority starts at 2, so grant 2
        #10;
        if (grant === 4'b0100) begin
            $display("[PASS] grant=0100 for req=1111 (round-robin after 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0100", grant);
            fail_count = fail_count + 1;
        end

        // All 4 requesting: after granting 2, priority starts at 3, so grant 3
        #10;
        if (grant === 4'b1000) begin
            $display("[PASS] grant=1000 for req=1111 (round-robin after 2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 1000", grant);
            fail_count = fail_count + 1;
        end

        // All 4 requesting: after granting 3, priority starts at 0, so grant 0
        #10;
        if (grant === 4'b0001) begin
            $display("[PASS] grant=0001 for req=1111 (round-robin wraps to 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0001", grant);
            fail_count = fail_count + 1;
        end

        // Only requesters 1 and 3: after granting 0, priority at 1, grant 1
        req = 4'b1010;
        #10;
        if (grant === 4'b0010) begin
            $display("[PASS] grant=0010 for req=1010 (skip absent, grant 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0010", grant);
            fail_count = fail_count + 1;
        end

        // Only requesters 1 and 3: after granting 1, priority at 2, skip 2, grant 3
        #10;
        if (grant === 4'b1000) begin
            $display("[PASS] grant=1000 for req=1010 (skip 2, grant 3)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 1000", grant);
            fail_count = fail_count + 1;
        end

        // Only requesters 1 and 3: after granting 3, priority at 0, skip 0, grant 1
        #10;
        if (grant === 4'b0010) begin
            $display("[PASS] grant=0010 for req=1010 (skip 0, grant 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0010", grant);
            fail_count = fail_count + 1;
        end

        // No requests: grant should be 0
        req = 4'b0000;
        #10;
        if (grant === 4'b0000) begin
            $display("[PASS] grant=0000 when no requests");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0000", grant);
            fail_count = fail_count + 1;
        end

        // Single request from requester 3 (priority was at 2 from last grant of 1)
        req = 4'b1000;
        #10;
        if (grant === 4'b1000) begin
            $display("[PASS] grant=1000 for single req 3");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 1000", grant);
            fail_count = fail_count + 1;
        end

        // Requesters 0 and 2: after granting 3, priority at 0, grant 0
        req = 4'b0101;
        #10;
        if (grant === 4'b0001) begin
            $display("[PASS] grant=0001 for req=0101 (priority at 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0001", grant);
            fail_count = fail_count + 1;
        end

        // Requesters 0 and 2: after granting 0, priority at 1, skip 1, grant 2
        #10;
        if (grant === 4'b0100) begin
            $display("[PASS] grant=0100 for req=0101 (skip 1, grant 2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0100", grant);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        req = 4'b0100;
        #10;
        if (grant === 4'b0100) begin
            $display("[PASS] grant=0100 after reset, req=0100 (priority resets to 0, skip to 2)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0100 after reset", grant);
            fail_count = fail_count + 1;
        end

        // Only requester 2: after granting 2, priority at 3, wrap to 2
        #10;
        if (grant === 4'b0100) begin
            $display("[PASS] grant=0100 single requester 2 again");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0100", grant);
            fail_count = fail_count + 1;
        end

        // All requesting again: after granting 2, priority at 3, grant 3
        req = 4'b1111;
        #10;
        if (grant === 4'b1000) begin
            $display("[PASS] grant=1000 for req=1111 (priority at 3)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 1000", grant);
            fail_count = fail_count + 1;
        end

        // Continue round-robin: grant 0
        #10;
        if (grant === 4'b0001) begin
            $display("[PASS] grant=0001 for req=1111 (priority at 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] grant=%b, expected 0001", grant);
            fail_count = fail_count + 1;
        end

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
