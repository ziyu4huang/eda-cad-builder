`timescale 1ns/1ps

module tb_rob_4entry;

    reg clk;
    reg rst;
    reg issue_en;
    reg [1:0] issue_tag;
    reg [2:0] issue_rd;
    reg [15:0] issue_value;
    reg complete_en;
    reg [1:0] complete_tag;
    reg [15:0] complete_value;
    wire retire_en;
    wire [2:0] retire_rd;
    wire [15:0] retire_value;
    wire retire_valid;
    wire full;

    rob_4entry uut (
        .clk(clk),
        .rst(rst),
        .issue_en(issue_en),
        .issue_tag(issue_tag),
        .issue_rd(issue_rd),
        .issue_value(issue_value),
        .complete_en(complete_en),
        .complete_tag(complete_tag),
        .complete_value(complete_value),
        .retire_en(retire_en),
        .retire_rd(retire_rd),
        .retire_value(retire_value),
        .retire_valid(retire_valid),
        .full(full)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_retire;
        input exp_retire_en;
        input [2:0] exp_rd;
        input [15:0] exp_value;
        input exp_valid;
        input exp_full;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (retire_en === exp_retire_en &&
                retire_valid === exp_valid &&
                full === exp_full &&
                (!exp_retire_en || (retire_rd === exp_rd && retire_value === exp_value))) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  retire_en=%b (exp %b), retire_valid=%b (exp %b), full=%b (exp %b)",
                         retire_en, exp_retire_en, retire_valid, exp_valid, full, exp_full);
                if (exp_retire_en)
                    $display("  retire_rd=%0d (exp %0d), retire_value=%0d (exp %0d)",
                             retire_rd, exp_rd, retire_value, exp_value);
            end
        end
    endtask

    initial begin
        $display("Testing 4-Entry Reorder Buffer...");

        // Initialize
        rst = 1;
        issue_en = 0; issue_tag = 0; issue_rd = 0; issue_value = 0;
        complete_en = 0; complete_tag = 0; complete_value = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "After reset release");

        // Test: Issue entry 0 (rd=1, value=0xAAAA)
        issue_en = 1; issue_tag = 2'd0; issue_rd = 3'd1; issue_value = 16'hAAAA;
        complete_en = 0;
        @(posedge clk); #1;
        issue_en = 0;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Issue entry 0, no retire yet");

        // Complete entry 0 with value 0x1234
        complete_en = 1; complete_tag = 2'd0; complete_value = 16'h1234;
        @(posedge clk); #1;
        complete_en = 0;
        // complete flag just set via NBA; retire sees old value this cycle
        // Retire will happen on the NEXT posedge
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Complete entry 0, retire not yet");

        @(posedge clk); #1;
        // NOW head=0 is valid+complete, retirement happens
        check_retire(1'b1, 3'd1, 16'h1234, 1'b1, 1'b0, "Retire entry 0, rd=1, val=0x1234");

        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "No more retirements");

        // Test: Issue 4 entries to fill ROB
        issue_en = 1; issue_tag = 2'd0; issue_rd = 3'd2; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_tag = 2'd1; issue_rd = 3'd3; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_tag = 2'd2; issue_rd = 3'd4; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_tag = 2'd3; issue_rd = 3'd5; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_en = 0;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b1, "ROB full after 4 issues");

        // Complete out of order: complete entry 2
        complete_en = 1; complete_tag = 2'd2; complete_value = 16'hCC;
        @(posedge clk); #1;
        complete_en = 0;
        @(posedge clk); #1;
        // Head=0 not complete, no retire
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b1, "Complete entry 2, head=0 not ready");

        // Complete entry 0
        complete_en = 1; complete_tag = 2'd0; complete_value = 16'hAA;
        @(posedge clk); #1;
        complete_en = 0;
        // complete just set, retire on next cycle
        @(posedge clk); #1;
        check_retire(1'b1, 3'd2, 16'hAA, 1'b1, 1'b0, "Retire entry 0 (rd=2, val=0xAA)");

        @(posedge clk); #1;
        // Head=1 not complete
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Head=1 not complete, no retire");

        // Complete entry 1
        complete_en = 1; complete_tag = 2'd1; complete_value = 16'hBB;
        @(posedge clk); #1;
        complete_en = 0;
        @(posedge clk); #1;
        // Head=1 now complete, retire
        check_retire(1'b1, 3'd3, 16'hBB, 1'b1, 1'b0, "Retire entry 1 (rd=3, val=0xBB)");

        @(posedge clk); #1;
        // Head=2 was already completed, should retire
        check_retire(1'b1, 3'd4, 16'hCC, 1'b1, 1'b0, "Retire entry 2 (rd=4, val=0xCC)");

        @(posedge clk); #1;
        // Head=3 not complete yet
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Head=3 not complete");

        // Complete entry 3
        complete_en = 1; complete_tag = 2'd3; complete_value = 16'hDD;
        @(posedge clk); #1;
        complete_en = 0;
        @(posedge clk); #1;
        check_retire(1'b1, 3'd5, 16'hDD, 1'b1, 1'b0, "Retire entry 3 (rd=5, val=0xDD)");

        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "All entries retired, ROB empty");

        // Test: Reset while entries are pending
        issue_en = 1; issue_tag = 2'd0; issue_rd = 3'd1; issue_value = 16'h100;
        @(posedge clk); #1;
        issue_tag = 2'd1; issue_rd = 3'd2; issue_value = 16'h200;
        @(posedge clk); #1;
        issue_en = 0;

        rst = 1;
        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "Reset clears all entries");

        rst = 0;
        @(posedge clk); #1;

        // After reset, ROB should be empty
        test_num = test_num + 1;
        if (full === 1'b0 && retire_en === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: ROB should be empty after reset, full=%b, retire_en=%b",
                     test_num, full, retire_en);
        end

        // Test: Sequential issue, in-order complete, in-order retire
        issue_en = 1; issue_tag = 2'd0; issue_rd = 3'd0; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_tag = 2'd1; issue_rd = 3'd1; issue_value = 16'h0;
        @(posedge clk); #1;
        issue_en = 0;

        complete_en = 1; complete_tag = 2'd0; complete_value = 16'h10;
        @(posedge clk); #1;
        complete_en = 0;
        @(posedge clk); #1;
        check_retire(1'b1, 3'd0, 16'h10, 1'b1, 1'b0, "In-order: retire entry 0");

        complete_en = 1; complete_tag = 2'd1; complete_value = 16'h20;
        @(posedge clk); #1;
        complete_en = 0;
        @(posedge clk); #1;
        check_retire(1'b1, 3'd1, 16'h20, 1'b1, 1'b0, "In-order: retire entry 1");

        @(posedge clk); #1;
        check_retire(1'b0, 3'd0, 16'd0, 1'b0, 1'b0, "No more to retire");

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
