`timescale 1ns/1ps

module tb_bus_arbiter_3m;

    reg clk, rst;
    reg [2:0] req;
    wire [2:0] bus_grant;
    wire bus_busy;
    reg [2:0] lock;

    bus_arbiter_3m uut (
        .clk(clk),
        .rst(rst),
        .req(req),
        .bus_grant(bus_grant),
        .bus_busy(bus_busy),
        .lock(lock)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [2:0] exp_grant;
        input exp_busy;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (bus_grant === exp_grant && bus_busy === exp_busy) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - grant=%b (exp %b), busy=%b (exp %b)",
                         test_num, test_desc, bus_grant, exp_grant, bus_busy, exp_busy);
            end
        end
    endtask

    initial begin
        $display("Testing 3-Master Bus Arbiter...");

        // Initialize
        rst = 1; req = 3'b000; lock = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(3'b000, 1'b0, "Reset state");

        rst = 0;
        @(posedge clk); #1;

        // Test: Single request from master 0
        req = 3'b001; lock = 3'b000;
        @(posedge clk); #1;
        check(3'b001, 1'b1, "Single req master 0");
        req = 3'b000;
        @(posedge clk); #1; // GRANTED->IDLE
        check(3'b000, 1'b0, "Bus released after grant");
        @(posedge clk); #1;

        // Test: Single request from master 1
        req = 3'b010;
        @(posedge clk); #1;
        check(3'b010, 1'b1, "Single req master 1");
        req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Single request from master 2
        req = 3'b100;
        @(posedge clk); #1;
        check(3'b100, 1'b1, "Single req master 2");
        req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Multiple requests - round robin
        // After master 2 was last granted, round-robin starts from master 0
        req = 3'b111; lock = 3'b000; // all request
        @(posedge clk); #1;
        check(3'b001, 1'b1, "RR: grant master 0 first");
        @(posedge clk); #1; // GRANTED -> IDLE
        // Still all requesting
        @(posedge clk); #1;
        check(3'b010, 1'b1, "RR: grant master 1 next");
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(3'b100, 1'b1, "RR: grant master 2 next");
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(3'b001, 1'b1, "RR: wrap around to master 0");
        req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Lock - master 1 locks bus
        req = 3'b010; lock = 3'b010;
        @(posedge clk); #1;
        check(3'b010, 1'b1, "Lock: master 1 granted+locked");
        // Master 1 keeps lock, other masters also request
        req = 3'b111;
        @(posedge clk); #1;
        check(3'b010, 1'b1, "Lock: master 1 retains bus");
        @(posedge clk); #1;
        check(3'b010, 1'b1, "Lock: master 1 still locked");
        // Release lock
        lock = 3'b000;
        req = 3'b010;
        @(posedge clk); #1;
        // Lock released, should go to IDLE
        @(posedge clk); #1;
        req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Fixed priority for urgent (locked) requests
        req = 3'b111; lock = 3'b110; // masters 1 and 2 are urgent
        @(posedge clk); #1;
        check(3'b010, 1'b1, "Priority: master 1 wins (lock prio)");
        lock = 3'b000; req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: Priority - master 0 locked wins over all
        req = 3'b111; lock = 3'b111;
        @(posedge clk); #1;
        check(3'b001, 1'b1, "Priority: master 0 highest prio");
        lock = 3'b000; req = 3'b000;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test: No requests
        req = 3'b000; lock = 3'b000;
        @(posedge clk); #1;
        check(3'b000, 1'b0, "No requests - idle");

        // Test: Reset during grant
        req = 3'b100;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(3'b000, 1'b0, "Reset during operation");
        rst = 0;
        req = 3'b000;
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

    // Timeout
    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
