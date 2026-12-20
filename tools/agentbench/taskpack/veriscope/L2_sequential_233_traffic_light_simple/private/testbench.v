`timescale 1ns/1ps

module tb_traffic_light_simple;

    reg clk, rst;
    wire red, yellow, green;

    traffic_light_simple uut(.clk(clk), .rst(rst), .red(red),
                             .yellow(yellow), .green(green));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_red, exp_yellow, exp_green;
        input [255:0] msg;
        begin
            if (red === exp_red && yellow === exp_yellow && green === exp_green) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: R=%b Y=%b G=%b, expected R=%b Y=%b G=%b",
                         msg, red, yellow, green, exp_red, exp_yellow, exp_green);
                fail_count = fail_count + 1;
            end
        end
    endtask

    integer i;

    initial begin
        // ====== Reset ======
        // Apply reset for 2 clock cycles
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // After reset: state=RED, counter=10
        check(1'b1, 1'b0, 1'b0, "after reset: RED");

        // ====== Test 1: RED state lasts 10 cycles ======
        // Counter starts at 10. It takes 10 posedges for counter to go
        // 10->9->8->7->6->5->4->3->2->1->(transition to GREEN, counter=8)
        // So RED should persist for 9 more posedges, and on the 10th it transitions.
        for (i = 1; i <= 9; i = i + 1) begin
            @(posedge clk); #1;
            check(1'b1, 1'b0, 1'b0, "RED state holding");
        end

        // 10th posedge: counter was 1, transitions to GREEN
        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b1, "transition to GREEN after 10 RED cycles");

        // ====== Test 2: GREEN state lasts 8 cycles ======
        for (i = 1; i <= 7; i = i + 1) begin
            @(posedge clk); #1;
            check(1'b0, 1'b0, 1'b1, "GREEN state holding");
        end

        // 8th posedge: transitions to YELLOW
        @(posedge clk); #1;
        check(1'b0, 1'b1, 1'b0, "transition to YELLOW after 8 GREEN cycles");

        // ====== Test 3: YELLOW state lasts 3 cycles ======
        // Transition posedge was cycle 1 (checked above). Now cycle 2:
        @(posedge clk); #1;
        check(1'b0, 1'b1, 1'b0, "YELLOW cycle 2");

        // Cycle 3:
        @(posedge clk); #1;
        check(1'b0, 1'b1, 1'b0, "YELLOW cycle 3");

        // 4th posedge from YELLOW entry: counter was 1, transitions to RED
        @(posedge clk); #1;
        check(1'b1, 1'b0, 1'b0, "transition to RED after 3 YELLOW cycles");

        // ====== Test 4: Second RED period starts correctly ======
        @(posedge clk); #1;
        check(1'b1, 1'b0, 1'b0, "second RED period cycle 2");

        @(posedge clk); #1;
        check(1'b1, 1'b0, 1'b0, "second RED period cycle 3");

        // ====== Test 5: Only one output active (mutual exclusion) ======
        for (i = 0; i < 10; i = i + 1) begin
            @(posedge clk); #1;
            if ((red + yellow + green) === 1) begin
                $display("[PASS] mutual exclusion: exactly one output active");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] mutual exclusion: R=%b Y=%b G=%b", red, yellow, green);
                fail_count = fail_count + 1;
            end
        end

        // ====== Test 6: Reset in the middle of a cycle ======
        // Advance until we hit GREEN
        while (green !== 1'b1) begin
            @(posedge clk); #1;
        end
        check(1'b0, 1'b0, 1'b1, "in GREEN before mid-cycle reset");

        // Apply reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check(1'b1, 1'b0, 1'b0, "reset from GREEN returns to RED");

        // Verify RED lasts 10 cycles from fresh reset
        for (i = 1; i <= 9; i = i + 1) begin
            @(posedge clk); #1;
        end
        @(posedge clk); #1;
        check(1'b0, 1'b0, 1'b1, "GREEN after full RED from mid-cycle reset");

        @(posedge clk); #1;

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
