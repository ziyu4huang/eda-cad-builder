`timescale 1ns/1ps

module tb_scoreboard_4;

    reg clk;
    reg rst;
    reg issue_en;
    reg [2:0] issue_rd;
    reg [2:0] issue_rs1;
    reg [2:0] issue_rs2;
    reg [2:0] complete_rd;
    reg complete_en;
    wire can_issue;
    wire stall_rs1;
    wire stall_rs2;

    scoreboard_4 uut (
        .clk(clk),
        .rst(rst),
        .issue_en(issue_en),
        .issue_rd(issue_rd),
        .issue_rs1(issue_rs1),
        .issue_rs2(issue_rs2),
        .complete_rd(complete_rd),
        .complete_en(complete_en),
        .can_issue(can_issue),
        .stall_rs1(stall_rs1),
        .stall_rs2(stall_rs2)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input exp_can;
        input exp_s1;
        input exp_s2;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (can_issue === exp_can && stall_rs1 === exp_s1 && stall_rs2 === exp_s2) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  can_issue=%b (exp %b), stall_rs1=%b (exp %b), stall_rs2=%b (exp %b)",
                         can_issue, exp_can, stall_rs1, exp_s1, stall_rs2, exp_s2);
            end
        end
    endtask

    initial begin
        $display("Testing Scoreboard Unit...");

        // Initialize
        rst = 1;
        issue_en = 0; issue_rd = 0; issue_rs1 = 0; issue_rs2 = 0;
        complete_en = 0; complete_rd = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // After reset: all clear, any instruction should be issuable
        issue_rd = 3'd1; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "After reset: no hazards");

        rst = 0;

        // Test 1: Issue instruction: ADD r1, r2, r3
        issue_en = 1; issue_rd = 3'd1; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "Issue ADD r1,r2,r3: can issue");
        @(posedge clk); #1;
        issue_en = 0;

        // Now r1 should be busy
        // Test 2: Try to issue instruction that reads r1: ADD r4, r1, r3
        issue_rd = 3'd4; issue_rs1 = 3'd1; issue_rs2 = 3'd3;
        #1;
        check(1'b0, 1'b1, 1'b0, "RAW hazard on rs1=r1");

        // Test 3: Try instruction that reads r1 as rs2: ADD r4, r2, r1
        issue_rd = 3'd4; issue_rs1 = 3'd2; issue_rs2 = 3'd1;
        #1;
        check(1'b0, 1'b0, 1'b1, "RAW hazard on rs2=r1");

        // Test 4: Try instruction that writes to busy register: ADD r1, r2, r3
        issue_rd = 3'd1; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        #1;
        check(1'b0, 1'b0, 1'b0, "WAW hazard: rd=r1 busy");

        // Test 5: Instruction with no hazards: ADD r4, r2, r3
        issue_rd = 3'd4; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        issue_en = 1;
        #1;
        check(1'b1, 1'b0, 1'b0, "No hazard: ADD r4,r2,r3");
        @(posedge clk); #1;
        issue_en = 0;

        // Now r1 and r4 are busy
        // Test 6: Both rs1 and rs2 have hazards
        issue_rd = 3'd5; issue_rs1 = 3'd1; issue_rs2 = 3'd4;
        #1;
        check(1'b0, 1'b1, 1'b1, "Both rs1=r1 and rs2=r4 busy");

        // Test 7: Complete r1
        complete_en = 1; complete_rd = 3'd1;
        @(posedge clk); #1;
        complete_en = 0;

        // r1 should be free now, r4 still busy
        issue_rd = 3'd5; issue_rs1 = 3'd1; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "After r1 complete: no hazard on rs1=r1");

        // r4 still busy
        issue_rd = 3'd5; issue_rs1 = 3'd4; issue_rs2 = 3'd3;
        #1;
        check(1'b0, 1'b1, 1'b0, "r4 still busy");

        // Test 8: r0 should never be busy
        // Issue with rd=r0
        issue_en = 1; issue_rd = 3'd0; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "rd=r0: can always issue");
        @(posedge clk); #1;
        issue_en = 0;

        // r0 should still not be busy. busy = {r4} only.
        // rd=5(free), rs1=0(r0 never busy), rs2=3(free) => can_issue=1
        issue_rd = 3'd5; issue_rs1 = 3'd0; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "r0 as source: no stall, can issue (rd=5 free)");

        // Test 9: Simultaneous issue and complete on same register
        // Complete r4 and issue with rd=r4 in same cycle
        complete_en = 1; complete_rd = 3'd4;
        issue_en = 1; issue_rd = 3'd4; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        // Before the clock edge: r4 is busy. can_issue should see r4 as busy (rd hazard)
        #1;
        check(1'b0, 1'b0, 1'b0, "Simultaneous complete/issue r4: rd busy, can_issue=0");
        @(posedge clk); #1;
        issue_en = 0; complete_en = 0;

        // After clock: complete clears r4, issue didn't happen (can_issue was 0)
        // So r4 should be free
        issue_rd = 3'd4; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        #1;
        check(1'b1, 1'b0, 1'b0, "After failed simult: r4 freed by complete");

        // Test 10: Issue takes priority when complete clears dependency allowing issue
        // Issue instruction rd=5, rs1=2, rs2=3 (no hazards)
        issue_en = 1; issue_rd = 3'd5; issue_rs1 = 3'd2; issue_rs2 = 3'd3;
        @(posedge clk); #1;
        issue_en = 0;
        // r5 is busy

        // Now complete r5 and simultaneously issue rd=6, rs1=5, rs2=3
        // rs1=r5 is busy (before clock edge), so can_issue should be 0
        complete_en = 1; complete_rd = 3'd5;
        issue_en = 1; issue_rd = 3'd6; issue_rs1 = 3'd5; issue_rs2 = 3'd3;
        #1;
        check(1'b0, 1'b1, 1'b0, "Simult: complete r5 + issue rs1=r5: stall (sees old busy)");
        @(posedge clk); #1;
        complete_en = 0;
        // After clock: r5 freed. Issue didn't happen. Now can_issue should be 1.
        #1;
        check(1'b1, 1'b0, 1'b0, "Next cycle after r5 freed: can issue");
        @(posedge clk); #1;
        issue_en = 0;

        // Test 11: Multiple registers busy
        // Issue three instructions in sequence
        issue_en = 1;
        issue_rd = 3'd1; issue_rs1 = 3'd0; issue_rs2 = 3'd0;
        @(posedge clk); #1;
        issue_rd = 3'd2; issue_rs1 = 3'd0; issue_rs2 = 3'd0;
        @(posedge clk); #1;
        issue_rd = 3'd3; issue_rs1 = 3'd0; issue_rs2 = 3'd0;
        @(posedge clk); #1;
        issue_en = 0;

        // r1, r2, r3, r6 are busy
        issue_rd = 3'd7; issue_rs1 = 3'd1; issue_rs2 = 3'd2;
        #1;
        check(1'b0, 1'b1, 1'b1, "Multiple busy: r1,r2 stall");

        // Complete all
        complete_en = 1; complete_rd = 3'd1;
        @(posedge clk); #1;
        complete_rd = 3'd2;
        @(posedge clk); #1;
        complete_rd = 3'd3;
        @(posedge clk); #1;
        complete_rd = 3'd6;
        @(posedge clk); #1;
        complete_en = 0;

        // All should be free now
        issue_rd = 3'd7; issue_rs1 = 3'd1; issue_rs2 = 3'd2;
        #1;
        check(1'b1, 1'b0, 1'b0, "All cleared: can issue");

        // Test 12: Stalled issue doesn't mark register busy
        // Issue rd=1 to make it busy
        issue_en = 1; issue_rd = 3'd1; issue_rs1 = 3'd0; issue_rs2 = 3'd0;
        @(posedge clk); #1;
        // r1 busy. Try to issue with hazard (rd=2, rs1=r1) - should stall
        issue_rd = 3'd2; issue_rs1 = 3'd1; issue_rs2 = 3'd0;
        #1;
        check(1'b0, 1'b1, 1'b0, "Stalled: rs1=r1 busy");
        @(posedge clk); #1;
        issue_en = 0;
        // r2 should NOT be busy (issue was stalled)
        // r1 is busy but we're not reading it. rd=3 not busy, rs1=2 not busy, rs2=0 never busy.
        issue_rd = 3'd3; issue_rs1 = 3'd2; issue_rs2 = 3'd0;
        #1;
        check(1'b1, 1'b0, 1'b0, "Stalled issue didn't mark r2 busy, can issue new instr");

        // Clean up
        complete_en = 1; complete_rd = 3'd1;
        @(posedge clk); #1;
        complete_en = 0;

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
