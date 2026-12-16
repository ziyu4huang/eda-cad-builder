`timescale 1ns/1ps

module tb_vending_fsm;

    reg clk, rst, coin_5, coin_10;
    wire dispense, change;

    vending_fsm uut(.clk(clk), .rst(rst), .coin_5(coin_5), .coin_10(coin_10),
                     .dispense(dispense), .change(change));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_dispense;
        input exp_change;
        input [255:0] msg;
        begin
            if (dispense === exp_dispense && change === exp_change) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: dispense=%b (exp %b), change=%b (exp %b)",
                         msg, dispense, exp_dispense, change, exp_change);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; coin_5 = 0; coin_10 = 0;
        #20;
        rst = 0;
        #1;
        check(1'b0, 1'b0, "after reset: idle");

        // ====== Test 1: 5+5+5 = 15 (dispense, no change) ======
        // Insert nickel 1
        @(posedge clk); #1;
        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b0, 1'b0, "5c inserted: no dispense (state=FIVE)");

        // Insert nickel 2
        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b0, 1'b0, "10c total: no dispense (state=TEN)");

        // Insert nickel 3
        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b1, 1'b0, "15c total: DISPENSE (state=FIFTEEN)");

        // Next cycle: auto-return to idle
        @(posedge clk); #1;
        check(1'b0, 1'b0, "auto return to IDLE after dispense");

        // ====== Test 2: 10+5 = 15 (dispense, no change) ======
        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b0, 1'b0, "10c inserted: no dispense (state=TEN)");

        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b1, 1'b0, "15c total: DISPENSE (state=FIFTEEN)");

        // Auto-return
        @(posedge clk); #1;
        check(1'b0, 1'b0, "auto return to IDLE");

        // ====== Test 3: 10+10 = 20 (dispense + change) ======
        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b0, 1'b0, "10c inserted: no dispense (state=TEN)");

        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b1, 1'b1, "20c total: DISPENSE + CHANGE (state=TWENTY)");

        // Auto-return
        @(posedge clk); #1;
        check(1'b0, 1'b0, "auto return to IDLE after change");

        // ====== Test 4: 5+10 = 15 (dispense, no change) ======
        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b0, 1'b0, "5c inserted: (state=FIVE)");

        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b1, 1'b0, "15c total: DISPENSE (state=FIFTEEN)");

        // Auto-return
        @(posedge clk); #1;
        check(1'b0, 1'b0, "auto return to IDLE");

        // ====== Test 5: No coins - stay idle ======
        @(posedge clk); #1;
        check(1'b0, 1'b0, "no coins: stay IDLE");

        @(posedge clk); #1;
        check(1'b0, 1'b0, "no coins: still IDLE");

        // ====== Test 6: Reset mid-transaction ======
        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b0, 1'b0, "5c inserted (state=FIVE)");

        coin_5 = 1;
        @(posedge clk); #1;
        coin_5 = 0;
        check(1'b0, 1'b0, "10c total (state=TEN)");

        // Reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check(1'b0, 1'b0, "reset mid-transaction: back to IDLE");

        // Verify can complete new transaction
        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b0, 1'b0, "10c after reset (state=TEN)");

        coin_10 = 1;
        @(posedge clk); #1;
        coin_10 = 0;
        check(1'b1, 1'b1, "20c: DISPENSE + CHANGE");

        @(posedge clk); #1;
        check(1'b0, 1'b0, "auto return to IDLE");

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
