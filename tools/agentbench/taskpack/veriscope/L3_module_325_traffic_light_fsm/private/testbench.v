`timescale 1ns/1ps

module tb_traffic_light_ctrl;

    reg clk;
    reg rst;
    reg [3:0] ns_green_time;
    reg [3:0] ew_green_time;
    wire [1:0] ns_light;
    wire [1:0] ew_light;

    traffic_light_ctrl uut (
        .clk(clk),
        .rst(rst),
        .ns_green_time(ns_green_time),
        .ew_green_time(ew_green_time),
        .ns_light(ns_light),
        .ew_light(ew_light)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Light encoding
    localparam [1:0] RED    = 2'b00;
    localparam [1:0] YELLOW = 2'b01;
    localparam [1:0] GREEN  = 2'b10;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_lights;
        input [1:0] exp_ns;
        input [1:0] exp_ew;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (ns_light === exp_ns && ew_light === exp_ew) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - ns=%b (exp %b), ew=%b (exp %b)",
                         test_num, test_desc, ns_light, exp_ns, ew_light, exp_ew);
            end
        end
    endtask

    integer i;

    initial begin
        $display("Testing Traffic Light Controller FSM...");

        // Initialize
        rst = 1;
        ns_green_time = 4'd3;
        ew_green_time = 4'd2;

        @(posedge clk); #1;
        @(posedge clk); #1;
        check_lights(GREEN, RED, "Reset state: NS green");

        rst = 0;

        // NS GREEN phase: 3 cycles
        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green cycle 1");

        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green cycle 2");

        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green cycle 3 (last)");

        // NS YELLOW phase: 2 cycles
        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow cycle 1");

        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow cycle 2 (last)");

        // EW GREEN phase: 2 cycles
        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green cycle 1");

        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green cycle 2 (last)");

        // EW YELLOW phase: 2 cycles
        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow cycle 1");

        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow cycle 2 (last)");

        // Back to NS GREEN
        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green again cycle 1");

        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green again cycle 2");

        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green again cycle 3 (last)");

        // NS YELLOW again
        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow again cycle 1");

        // Test with different durations: ns=1, ew=4
        rst = 1;
        ns_green_time = 4'd1;
        ew_green_time = 4'd4;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_lights(GREEN, RED, "Reset with ns=1 ew=4");

        rst = 0;

        // NS GREEN: 1 cycle
        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green 1 cycle");

        // NS YELLOW: 2 cycles
        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow c1 (ns=1)");

        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow c2 (ns=1)");

        // EW GREEN: 4 cycles
        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green c1 (ew=4)");

        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green c2 (ew=4)");

        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green c3 (ew=4)");

        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green c4 (ew=4)");

        // EW YELLOW: 2 cycles
        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow c1 (ew=4)");

        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow c2 (ew=4)");

        // Back to NS GREEN
        @(posedge clk); #1;
        check_lights(GREEN, RED, "Back to NS green (ns=1)");

        // Test with ns_green_time = 0 (treated as 1)
        rst = 1;
        ns_green_time = 4'd0;
        ew_green_time = 4'd1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_lights(GREEN, RED, "Reset ns=0(->1) ew=1");

        rst = 0;

        // NS GREEN: 1 cycle (0 treated as 1)
        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green (ns=0->1)");

        // NS YELLOW
        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow c1 (ns=0)");

        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow c2 (ns=0)");

        // EW GREEN: 1 cycle
        @(posedge clk); #1;
        check_lights(RED, GREEN, "EW green (ew=1)");

        // EW YELLOW
        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow c1 (ew=1)");

        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow c2 (ew=1)");

        // Back to NS GREEN
        @(posedge clk); #1;
        check_lights(GREEN, RED, "NS green again (ns=0)");

        // Test with max duration ns=15, ew=15
        rst = 1;
        ns_green_time = 4'd15;
        ew_green_time = 4'd15;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // NS GREEN for 15 cycles
        for (i = 0; i < 15; i = i + 1) begin
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (ns_light === GREEN && ew_light === RED) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: NS green cycle %0d (ns=15) - ns=%b ew=%b",
                         test_num, i+1, ns_light, ew_light);
            end
        end

        // Should be NS_YELLOW now
        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow after 15 green");

        @(posedge clk); #1;
        check_lights(YELLOW, RED, "NS yellow c2 after 15 green");

        // EW GREEN for 15 cycles
        for (i = 0; i < 15; i = i + 1) begin
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (ns_light === RED && ew_light === GREEN) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: EW green cycle %0d (ew=15) - ns=%b ew=%b",
                         test_num, i+1, ns_light, ew_light);
            end
        end

        // Should be EW_YELLOW
        @(posedge clk); #1;
        check_lights(RED, YELLOW, "EW yellow after 15 green");

        // Test safety: both should never be green at the same time
        // Already verified by all checks above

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
