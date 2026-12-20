`timescale 1ns/1ps

module tb_round_robin_arb;

    reg        clk;
    reg        rst;
    reg  [3:0] req;
    wire [3:0] grant;

    round_robin_arb uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .grant(grant)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Clock generation
    initial clk = 0;
    always #5 clk = ~clk;

    task check;
        input [3:0] exp_grant;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            @(posedge clk);
            #1;
            if (grant === exp_grant) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - grant=%b (exp %b), req=%b",
                         test_num, test_desc, grant, exp_grant, req);
            end
        end
    endtask

    initial begin
        $display("Testing 4-Input Round-Robin Arbiter...");

        // Reset
        rst = 1;
        req = 4'b0000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // After reset, grant should be 0
        test_num = test_num + 1;
        if (grant === 4'b0000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: reset - grant=%b (exp 0000)", test_num, grant);
        end

        rst = 0;

        // Test 1: Single requester 0 (ptr=0, req[0]=1 -> grant[0])
        req = 4'b0001;
        check(4'b0001, "single req0, ptr=0");

        // ptr now at 1. req=0001, search from 1: 1(0),2(0),3(0),0(1) -> grant[0]
        req = 4'b0001;
        check(4'b0001, "single req0, ptr=1");

        // ptr now at 1. req=0010, search from 1: 1(1) -> grant[1]
        req = 4'b0010;
        check(4'b0010, "single req1, ptr=1");

        // ptr now at 2. req=1111, search from 2: 2(1) -> grant[2]
        req = 4'b1111;
        check(4'b0100, "all req, ptr=2");

        // ptr now at 3. req=1111, search from 3: 3(1) -> grant[3]
        req = 4'b1111;
        check(4'b1000, "all req, ptr=3");

        // ptr now at 0. req=1111, search from 0: 0(1) -> grant[0]
        req = 4'b1111;
        check(4'b0001, "all req, ptr=0");

        // ptr now at 1. req=1111, search from 1: 1(1) -> grant[1]
        req = 4'b1111;
        check(4'b0010, "all req, ptr=1");

        // ptr now at 2. req=1010, search from 2: 2(0),3(1) -> grant[3]
        req = 4'b1010;
        check(4'b1000, "req=1010, ptr=2");

        // ptr now at 0. req=1010, search from 0: 0(0),1(1) -> grant[1]
        req = 4'b1010;
        check(4'b0010, "req=1010, ptr=0");

        // ptr now at 2. req=0101, search from 2: 2(1) -> grant[2]
        req = 4'b0101;
        check(4'b0100, "req=0101, ptr=2");

        // ptr now at 3. req=0101, search from 3: 3(0),0(1) -> grant[0]
        req = 4'b0101;
        check(4'b0001, "req=0101, ptr=3");

        // ptr now at 1. No requests
        req = 4'b0000;
        check(4'b0000, "no requests");

        // ptr stays at 1 (no grant issued). req=1000, search from 1: 1(0),2(0),3(1) -> grant[3]
        req = 4'b1000;
        check(4'b1000, "req=1000, ptr=1");

        // ptr now at 0. req=0100, search from 0: 0(0),1(0),2(1) -> grant[2]
        req = 4'b0100;
        check(4'b0100, "req=0100, ptr=0");

        // ptr now at 3. req=0110, search from 3: 3(0),0(0),1(1) -> grant[1]
        req = 4'b0110;
        check(4'b0010, "req=0110, ptr=3");

        // ptr now at 2. req=0110, search from 2: 2(1) -> grant[2]
        req = 4'b0110;
        check(4'b0100, "req=0110, ptr=2");

        // Test reset in the middle
        rst = 1;
        req = 4'b1111;
        @(posedge clk); #1;
        rst = 0;
        test_num = test_num + 1;
        if (grant === 4'b0000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: mid reset - grant=%b (exp 0000)", test_num, grant);
        end

        // After reset ptr=0. req=1111, search from 0: 0(1) -> grant[0]
        req = 4'b1111;
        check(4'b0001, "after mid reset, all req");

        // ptr at 1. req=1100, search from 1: 1(0),2(1) -> grant[2]
        req = 4'b1100;
        check(4'b0100, "req=1100, ptr=1");

        // ptr at 3. req=1100, search from 3: 3(1) -> grant[3]
        req = 4'b1100;
        check(4'b1000, "req=1100, ptr=3");

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end

endmodule
