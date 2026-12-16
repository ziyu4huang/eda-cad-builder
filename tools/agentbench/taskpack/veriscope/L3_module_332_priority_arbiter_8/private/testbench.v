`timescale 1ns/1ps

module tb_priority_arb_8;

    reg clk;
    reg rst;
    reg [7:0] req;
    reg [7:0] mask;
    wire [7:0] grant;
    wire grant_valid;

    priority_arb_8 uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .mask(mask),
        .grant(grant),
        .grant_valid(grant_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] exp_grant;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (grant === exp_grant && grant_valid === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  grant=%b (exp %b), grant_valid=%b (exp %b)",
                         grant, exp_grant, grant_valid, exp_valid);
            end
        end
    endtask

    initial begin
        $display("Testing 8-Input Fixed-Priority Arbiter...");

        // Reset
        rst = 1; req = 0; mask = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "Reset state");

        rst = 0;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "No requests");

        // Single request bit 0 (highest priority)
        req = 8'b00000001; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00000001, 1'b1, "Single req bit 0");

        // Single request bit 7 (lowest priority)
        req = 8'b10000000; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b10000000, 1'b1, "Single req bit 7");

        // Multiple requests, bit 0 wins
        req = 8'b11111111; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00000001, 1'b1, "All req, bit 0 wins");

        // Multiple requests, bit 0 masked, bit 1 wins
        req = 8'b11111111; mask = 8'b00000001;
        @(posedge clk); #1;
        check(8'b00000010, 1'b1, "All req, bit 0 masked, bit 1 wins");

        // Mask low 4 bits, req on bits 3 and 5
        req = 8'b00101000; mask = 8'b00001111;
        @(posedge clk); #1;
        check(8'b00100000, 1'b1, "Req 3,5 mask low4, bit 5 wins");

        // All requests masked
        req = 8'b11111111; mask = 8'b11111111;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "All masked, no grant");

        // No requests
        req = 8'b00000000; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "No requests, no grant");

        // Request bit 4 only
        req = 8'b00010000; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00010000, 1'b1, "Single req bit 4");

        // Request bits 2,4,6 - bit 2 wins
        req = 8'b01010100; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00000100, 1'b1, "Req 2,4,6 bit 2 wins");

        // Mask bit 2, now bit 4 wins
        req = 8'b01010100; mask = 8'b00000100;
        @(posedge clk); #1;
        check(8'b00010000, 1'b1, "Req 2,4,6 mask 2, bit 4 wins");

        // Mask bits 2 and 4, now bit 6 wins
        req = 8'b01010100; mask = 8'b00010100;
        @(posedge clk); #1;
        check(8'b01000000, 1'b1, "Req 2,4,6 mask 2,4, bit 6 wins");

        // Mask all of 2,4,6 - no grant
        req = 8'b01010100; mask = 8'b01010100;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "Req 2,4,6 all masked, no grant");

        // Test priority chain: request bits 1,3,5,7
        req = 8'b10101010; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00000010, 1'b1, "Req 1,3,5,7 bit 1 wins");

        req = 8'b10101010; mask = 8'b00000010;
        @(posedge clk); #1;
        check(8'b00001000, 1'b1, "Req 1,3,5,7 mask 1, bit 3 wins");

        req = 8'b10101010; mask = 8'b00001010;
        @(posedge clk); #1;
        check(8'b00100000, 1'b1, "Req 1,3,5,7 mask 1,3 bit 5 wins");

        req = 8'b10101010; mask = 8'b00101010;
        @(posedge clk); #1;
        check(8'b10000000, 1'b1, "Req 1,3,5,7 mask 1,3,5 bit 7 wins");

        // Reset during active grant
        req = 8'b11111111; mask = 8'b0;
        @(posedge clk); #1;
        check(8'b00000001, 1'b1, "Active grant before reset");
        rst = 1;
        @(posedge clk); #1;
        check(8'b0, 1'b0, "Reset clears grant");
        rst = 0;
        req = 8'b0; mask = 8'b0;
        @(posedge clk); #1;

        // Req with irrelevant mask (mask on bits without requests)
        req = 8'b00000001; mask = 8'b11111110;
        @(posedge clk); #1;
        check(8'b00000001, 1'b1, "Req 0 mask others, bit 0 still grants");

        // Only bit 7 requests, mask on bit 6
        req = 8'b10000000; mask = 8'b01000000;
        @(posedge clk); #1;
        check(8'b10000000, 1'b1, "Req 7 mask 6, bit 7 grants");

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

    // Timeout
    initial begin
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
