`timescale 1ns/1ps

module tb_hw_scheduler_4;

    reg clk, rst;
    reg [3:0] task_req;
    reg [7:0] task_priority;
    reg [7:0] time_quantum;
    wire [1:0] active_task;
    wire task_active;
    wire context_switch;

    hw_scheduler_4 uut (
        .clk(clk), .rst(rst),
        .task_req(task_req),
        .task_priority(task_priority),
        .time_quantum(time_quantum),
        .active_task(active_task),
        .task_active(task_active),
        .context_switch(context_switch)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [1:0] exp_task;
        input exp_active;
        input exp_switch;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (active_task !== exp_task || task_active !== exp_active || context_switch !== exp_switch) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - task=%0d(%0d) active=%b(%b) switch=%b(%b)",
                         test_num, desc, active_task, exp_task, task_active, exp_active, context_switch, exp_switch);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 4-Task Hardware Scheduler...");

        rst = 1; task_req = 4'b0000; task_priority = 8'h00; time_quantum = 8'd4;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: No tasks requesting
        check(2'd0, 1'b0, 1'b0, "No tasks idle");

        // Test 2: Single task requests
        task_req = 4'b0001; // Task 0 requests
        task_priority = 8'b00_00_00_01; // T0=1, rest 0
        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b1, "Task 0 starts");

        // Test 3: Task 0 running, no context switch
        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b0, "Task 0 running cycle 2");

        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b0, "Task 0 running cycle 3");

        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b0, "Task 0 running cycle 4");

        // Test 4: Time quantum expires (counter reaches 4 = time_quantum)
        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b1, "Time quantum expired reselect");

        // Test 5: Higher priority task preempts
        task_req = 4'b0011; // Task 0 and Task 1 both request
        task_priority = 8'b00_00_11_01; // T0=1, T1=3
        @(posedge clk); #1;
        check(2'd1, 1'b1, 1'b1, "Task 1 preempts (higher prio)");

        // Run task 1 for a few cycles
        @(posedge clk); #1;
        check(2'd1, 1'b1, 1'b0, "Task 1 running");

        // Test 6: Equal priority, lowest index wins
        task_priority = 8'b00_00_10_10; // T0=2, T1=2 - equal
        // Task 1 is currently running. On next quantum expiry, T0 should win.
        @(posedge clk); #1; // cycle 3
        @(posedge clk); #1; // cycle 4
        @(posedge clk); #1; // cycle 5 = quantum fires
        check(2'd0, 1'b1, 1'b1, "Quantum expires, T0 wins tie");

        // Test 7: Current task drops request
        task_req = 4'b0010; // Only Task 1 requesting now
        @(posedge clk); #1;
        check(2'd1, 1'b1, 1'b1, "T0 drops, switch to T1");

        // Test 8: All tasks drop
        task_req = 4'b0000;
        @(posedge clk); #1;
        check(2'd0, 1'b0, 1'b1, "All tasks drop");

        // Test 9: Multiple tasks, priority selection
        task_req = 4'b1111;
        // T0=0, T1=1, T2=2, T3=3
        task_priority = 8'b11_10_01_00;
        @(posedge clk); #1;
        check(2'd3, 1'b1, 1'b1, "T3 highest priority");

        // Test 10: Task 3 drops, Task 2 takes over
        task_req = 4'b0111;
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b1, "T3 drops, T2 takes over");

        // Test 11: Run task 2 for full quantum
        time_quantum = 8'd3;
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b0, "T2 running cycle 2");
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b0, "T2 running cycle 3");
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b1, "T2 quantum expired");

        // Test 12: After quantum, T2 still highest
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b0, "T2 reselected");

        // Test 13: Reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check(2'd0, 1'b0, 1'b0, "After reset idle");

        // Test 14: Preemption mid-slice
        task_req = 4'b0001;
        task_priority = 8'b00_00_00_01;
        time_quantum = 8'd10;
        @(posedge clk); #1;
        check(2'd0, 1'b1, 1'b1, "T0 starts for preempt test");
        @(posedge clk); #1;
        // Now T2 requests with higher priority mid-slice
        task_req = 4'b0101;
        task_priority = 8'b00_11_00_01; // T2=3 > T0=1
        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b1, "T2 preempts T0 mid-slice");

        @(posedge clk); #1;
        check(2'd2, 1'b1, 1'b0, "T2 running after preempt");

        @(posedge clk); #1;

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
