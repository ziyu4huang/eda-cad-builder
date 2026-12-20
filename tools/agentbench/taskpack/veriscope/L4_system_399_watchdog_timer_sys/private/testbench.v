`timescale 1ns/1ps

module tb_watchdog_sys;

    reg clk;
    reg rst;
    reg kick;
    reg [15:0] timeout_val;
    reg enable;
    wire wdt_interrupt;
    wire wdt_reset;
    wire [15:0] counter;

    watchdog_sys uut (
        .clk(clk),
        .rst(rst),
        .kick(kick),
        .timeout_val(timeout_val),
        .enable(enable),
        .wdt_interrupt(wdt_interrupt),
        .wdt_reset(wdt_reset),
        .counter(counter)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    initial begin
        $display("Testing Watchdog Timer System...");

        // Initialize
        rst = 1; kick = 0; timeout_val = 16'd20; enable = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({48'd0, counter}, {48'd0, 16'd0}, "Reset: counter=0");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Reset: interrupt=0");
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "Reset: wdt_reset=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: Disabled watchdog doesn't count ===
        enable = 0;
        repeat (5) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd0}, "Disabled: counter stays 0");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Disabled: no interrupt");

        // === Test 2: Enable and count to timeout ===
        // timeout_val = 20, 75% = (20*3)/4 = 15
        timeout_val = 16'd20;
        enable = 1;
        @(posedge clk);
        #1;

        // Counter should now be 1
        check({48'd0, counter}, {48'd0, 16'd1}, "Counting: counter=1");

        // Count up to 14 (threshold-1)
        // We're at 1, need to get to 14: 13 more cycles
        repeat (13) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd14}, "Pre-threshold: counter=14");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Pre-threshold: no interrupt");

        // One more cycle -> counter = 15 = threshold
        @(posedge clk);
        #1;
        check({48'd0, counter}, {48'd0, 16'd15}, "At threshold: counter=15");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b1}, "At threshold: interrupt=1");
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "At threshold: no reset yet");

        // Continue counting to 19 (timeout-1)
        repeat (4) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd19}, "Pre-timeout: counter=19");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b1}, "Pre-timeout: interrupt stays");
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "Pre-timeout: no reset");

        // One more cycle -> counter = 20 = timeout
        @(posedge clk);
        #1;
        check({48'd0, counter}, {48'd0, 16'd20}, "At timeout: counter=20");
        check({63'd0, wdt_reset}, {63'd0, 1'b1}, "At timeout: wdt_reset=1");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b1}, "At timeout: interrupt=1");

        // === Test 3: Counter stops after wdt_reset ===
        @(posedge clk); @(posedge clk);
        #1;
        check({48'd0, counter}, {48'd0, 16'd20}, "Stopped: counter=20");
        check({63'd0, wdt_reset}, {63'd0, 1'b1}, "Stopped: reset stays");

        // === Test 4: Kick does NOT clear wdt_reset ===
        kick = 1;
        @(posedge clk);
        #1;
        kick = 0;
        check({63'd0, wdt_reset}, {63'd0, 1'b1}, "Kick during reset: reset stays");

        // === Test 5: System reset clears wdt_reset ===
        rst = 1;
        @(posedge clk);
        #1;
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "System reset: wdt_reset cleared");
        check({48'd0, counter}, {48'd0, 16'd0}, "System reset: counter=0");
        rst = 0;
        @(posedge clk);
        #1;

        // === Test 6: Kick before threshold ===
        enable = 1;
        timeout_val = 16'd20;
        // Count for 10 cycles
        repeat (10) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd10}, "Before kick: counter=10");

        kick = 1;
        @(posedge clk);
        #1;
        kick = 0;
        check({48'd0, counter}, {48'd0, 16'd0}, "After kick: counter=0");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "After kick: interrupt cleared");

        // Counter should resume counting
        repeat (5) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd5}, "After kick resume: counter=5");

        // === Test 7: Kick after interrupt (but before timeout) ===
        // Continue counting to 15 (threshold)
        repeat (10) begin
            @(posedge clk);
            #1;
        end
        check({48'd0, counter}, {48'd0, 16'd15}, "Interrupt active: counter=15");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b1}, "Interrupt active: interrupt=1");

        kick = 1;
        @(posedge clk);
        #1;
        kick = 0;
        check({48'd0, counter}, {48'd0, 16'd0}, "Kick clears: counter=0");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Kick clears: interrupt=0");

        // === Test 8: Disable clears everything ===
        repeat (10) begin
            @(posedge clk);
            #1;
        end
        enable = 0;
        @(posedge clk);
        #1;
        check({48'd0, counter}, {48'd0, 16'd0}, "Disable: counter=0");
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Disable: interrupt=0");
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "Disable: reset=0");

        // === Test 9: Disable clears wdt_reset ===
        enable = 1;
        timeout_val = 16'd8; // 75% = 6
        // Count to timeout
        repeat (9) begin
            @(posedge clk);
            #1;
        end
        // counter should be 8, wdt_reset should be 1
        check({63'd0, wdt_reset}, {63'd0, 1'b1}, "Timeout reached: wdt_reset=1");

        enable = 0;
        @(posedge clk);
        #1;
        check({63'd0, wdt_reset}, {63'd0, 1'b0}, "Disable clears reset: wdt_reset=0");

        // === Test 10: Small timeout_val = 4, threshold = 3 ===
        enable = 1;
        timeout_val = 16'd4;
        @(posedge clk); #1; // counter = 1
        @(posedge clk); #1; // counter = 2
        check({63'd0, wdt_interrupt}, {63'd0, 1'b0}, "Small: counter=2, no interrupt");
        @(posedge clk); #1; // counter = 3 = threshold
        check({63'd0, wdt_interrupt}, {63'd0, 1'b1}, "Small: counter=3, interrupt=1");
        @(posedge clk); #1; // counter = 4 = timeout
        check({63'd0, wdt_reset}, {63'd0, 1'b1}, "Small: counter=4, reset=1");

        // Cleanup
        enable = 0;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
