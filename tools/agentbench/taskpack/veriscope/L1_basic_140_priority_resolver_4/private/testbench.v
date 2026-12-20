`timescale 1ns/1ps

module tb_priority_resolver_4;
    reg [3:0] req;
    wire [3:0] grant;

    // Instantiate the module under test
    priority_resolver_4 uut (
        .req(req),
        .grant(grant)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing priority_resolver_4...");

        // Test all 16 possible input combinations

        // Test 1: req=0000 -> grant=0000
        req = 4'b0000; #10;
        if (grant === 4'b0000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: req=%b grant=%b (expected 0000)", req, grant);
        end

        // Test 2: req=0001 -> grant=0001
        req = 4'b0001; #10;
        if (grant === 4'b0001) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: req=%b grant=%b (expected 0001)", req, grant);
        end

        // Test 3: req=0010 -> grant=0010
        req = 4'b0010; #10;
        if (grant === 4'b0010) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: req=%b grant=%b (expected 0010)", req, grant);
        end

        // Test 4: req=0011 -> grant=0010 (bit 1 > bit 0)
        req = 4'b0011; #10;
        if (grant === 4'b0010) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: req=%b grant=%b (expected 0010)", req, grant);
        end

        // Test 5: req=0100 -> grant=0100
        req = 4'b0100; #10;
        if (grant === 4'b0100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: req=%b grant=%b (expected 0100)", req, grant);
        end

        // Test 6: req=0101 -> grant=0100 (bit 2 > bit 0)
        req = 4'b0101; #10;
        if (grant === 4'b0100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: req=%b grant=%b (expected 0100)", req, grant);
        end

        // Test 7: req=0110 -> grant=0100 (bit 2 > bit 1)
        req = 4'b0110; #10;
        if (grant === 4'b0100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: req=%b grant=%b (expected 0100)", req, grant);
        end

        // Test 8: req=0111 -> grant=0100 (bit 2 highest)
        req = 4'b0111; #10;
        if (grant === 4'b0100) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: req=%b grant=%b (expected 0100)", req, grant);
        end

        // Test 9: req=1000 -> grant=1000
        req = 4'b1000; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 9: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 10: req=1001 -> grant=1000 (bit 3 > bit 0)
        req = 4'b1001; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 10: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 11: req=1010 -> grant=1000 (bit 3 > bit 1)
        req = 4'b1010; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 11: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 12: req=1011 -> grant=1000 (bit 3 highest)
        req = 4'b1011; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 12: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 13: req=1100 -> grant=1000 (bit 3 > bit 2)
        req = 4'b1100; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 13: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 14: req=1101 -> grant=1000 (bit 3 highest)
        req = 4'b1101; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 14: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 15: req=1110 -> grant=1000 (bit 3 highest)
        req = 4'b1110; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 15: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Test 16: req=1111 -> grant=1000 (all active, bit 3 wins)
        req = 4'b1111; #10;
        if (grant === 4'b1000) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 16: req=%b grant=%b", req, grant);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16: req=%b grant=%b (expected 1000)", req, grant);
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
