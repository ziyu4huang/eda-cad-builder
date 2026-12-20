`timescale 1ns/1ps

module tb_one_hot_fsm_4;

    reg clk, rst, go, back;
    wire [3:0] state;

    one_hot_fsm_4 uut(.clk(clk), .rst(rst), .go(go), .back(back), .state(state));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [3:0] exp_state;
        input [255:0] msg;
        begin
            if (state === exp_state) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: state=%b (exp %b)", msg, state, exp_state);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; go = 0; back = 0;
        #20;
        rst = 0;
        #10;
        check(4'b0001, "after reset: S0");

        // ====== Test 1: Advance forward through all states ======
        go = 1; back = 0;
        #10;
        check(4'b0010, "go: S0->S1");

        #10;
        check(4'b0100, "go: S1->S2");

        #10;
        check(4'b1000, "go: S2->S3");

        #10;
        check(4'b0001, "go: S3->S0 (wrap)");

        #10;
        check(4'b0010, "go: S0->S1 again");

        // ====== Test 2: Stop (no go, no back) ======
        go = 0; back = 0;
        #10;
        check(4'b0010, "hold: S1 stays");

        #10;
        check(4'b0010, "hold: S1 still stays");

        // ====== Test 3: Go backward ======
        go = 0; back = 1;
        #10;
        check(4'b0001, "back: S1->S0");

        #10;
        check(4'b1000, "back: S0->S3 (wrap)");

        #10;
        check(4'b0100, "back: S3->S2");

        #10;
        check(4'b0010, "back: S2->S1");

        #10;
        check(4'b0001, "back: S1->S0");

        // ====== Test 4: go has priority over back ======
        go = 1; back = 1;
        #10;
        check(4'b0010, "go+back: go priority, S0->S1");

        #10;
        check(4'b0100, "go+back: go priority, S1->S2");

        // ====== Test 5: Reset from arbitrary state ======
        rst = 1;
        #10;
        rst = 0;
        go = 0; back = 0;
        check(4'b0001, "reset from S2: back to S0");

        // ====== Test 6: go forward two, back one ======
        go = 1; back = 0;
        #10;
        check(4'b0010, "go: S0->S1");

        #10;
        check(4'b0100, "go: S1->S2");

        go = 0; back = 1;
        #10;
        check(4'b0010, "back: S2->S1");

        go = 1; back = 0;
        #10;
        check(4'b0100, "go: S1->S2");

        #10;
        check(4'b1000, "go: S2->S3");

        #10;
        check(4'b0001, "go: S3->S0 (wrap)");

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
