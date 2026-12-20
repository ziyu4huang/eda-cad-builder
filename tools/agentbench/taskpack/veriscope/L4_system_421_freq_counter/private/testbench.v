`timescale 1ns/1ps

module tb_freq_counter;

    reg clk_ref, rst;
    reg signal_in;
    reg [15:0] gate_time;
    wire [31:0] freq_count;
    wire count_valid;

    freq_counter uut (
        .clk_ref(clk_ref), .rst(rst),
        .signal_in(signal_in),
        .gate_time(gate_time),
        .freq_count(freq_count),
        .count_valid(count_valid)
    );

    // Reference clock: 10ns period (100 MHz)
    initial clk_ref = 0;
    always #5 clk_ref = ~clk_ref;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input cond;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (cond) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s (freq_count=%0d, count_valid=%b)",
                         test_num, desc, freq_count, count_valid);
            end
        end
    endtask

    // Generate signal_in with configurable half-period
    reg sig_enable;
    integer sig_half_period;
    initial begin
        signal_in = 0;
        sig_enable = 0;
        sig_half_period = 50; // default: 50ns half-period = 100ns period = 10 MHz
    end

    always begin
        #1;
        if (sig_enable) begin
            #(sig_half_period - 1);
            signal_in = ~signal_in;
        end
    end

    integer i;
    integer wait_cycles;

    initial begin
        $display("Testing Frequency Counter...");

        rst = 1; gate_time = 16'd100; signal_in = 0; sig_enable = 0;
        @(posedge clk_ref); #1;
        @(posedge clk_ref); #1;

        check(freq_count === 32'd0, "Reset: freq_count=0");
        check(count_valid === 1'b0, "Reset: count_valid=0");

        rst = 0;
        @(posedge clk_ref); #1;

        // ---- Test 1: No signal, gate_time=20 ----
        gate_time = 16'd20;
        signal_in = 0;
        sig_enable = 0;

        // Wait for gate to complete (20 cycles + margin for first cycle)
        for (i = 0; i < 25; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        // Wait for count_valid pulse
        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 30) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end
        check(count_valid === 1'b1, "No signal: count_valid pulsed");
        check(freq_count === 32'd0, "No signal: freq_count=0");

        // ---- Test 2: Constant high signal (no edges) ----
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;
        signal_in = 1;
        gate_time = 16'd20;

        for (i = 0; i < 30; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 30) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end
        // After reset with signal_in=1, the synchronizer sees one rising edge
        // as sync_ff2 transitions from 0 to 1. So count may be 0 or 1.
        check(freq_count <= 32'd1, "Constant high: freq_count<=1");

        // ---- Test 3: Known frequency signal ----
        // Signal: toggling every 25ns => period 50ns => 20 MHz
        // Gate time = 100 ref clocks = 1000ns
        // Expected edges in 1000ns at 20 MHz = ~20 rising edges
        // Due to synchronizer latency (2-3 cycles), count may differ by 1-2
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;
        signal_in = 0;
        sig_half_period = 25;
        sig_enable = 1;
        gate_time = 16'd100;

        // Wait for first measurement to complete
        // gate_time=100 + some overhead
        for (i = 0; i < 110; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        // Find count_valid pulse
        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 20) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end

        check(count_valid === 1'b1, "20MHz signal: count_valid pulsed");
        // With 100 ref cycles (1000ns) and 50ns signal period, expect ~19-20 edges
        // Synchronizer adds 2-3 cycle latency, so allow range
        check(freq_count >= 32'd17 && freq_count <= 32'd21,
              "20MHz signal: freq_count in range [17,21]");

        sig_enable = 0;
        signal_in = 0;

        // ---- Test 4: Slower signal ----
        // Signal: toggling every 100ns => period 200ns => 5 MHz
        // Gate time = 200 ref clocks = 2000ns
        // Expected: ~10 rising edges
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;
        sig_half_period = 100;
        sig_enable = 1;
        gate_time = 16'd200;

        for (i = 0; i < 210; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 30) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end

        check(count_valid === 1'b1, "5MHz signal: count_valid pulsed");
        check(freq_count >= 32'd8 && freq_count <= 32'd12,
              "5MHz signal: freq_count in range [8,12]");

        sig_enable = 0;
        signal_in = 0;

        // ---- Test 5: count_valid is only 1 cycle ----
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;
        gate_time = 16'd10;

        for (i = 0; i < 15; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 20) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end

        if (count_valid === 1'b1) begin
            @(posedge clk_ref); #1;
            check(count_valid === 1'b0, "count_valid: single cycle pulse");
        end else begin
            check(1'b0, "count_valid never went high for single-cycle test");
        end

        // ---- Test 6: freq_count holds value between updates ----
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;
        sig_half_period = 25;
        sig_enable = 1;
        gate_time = 16'd50;

        // Wait for measurement
        for (i = 0; i < 60; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        wait_cycles = 0;
        while (count_valid !== 1'b1 && wait_cycles < 20) begin
            @(posedge clk_ref); #1;
            wait_cycles = wait_cycles + 1;
        end

        begin : hold_check
            reg [31:0] saved_count;
            saved_count = freq_count;
            @(posedge clk_ref); #1;
            @(posedge clk_ref); #1;
            check(freq_count === saved_count, "freq_count holds value");
        end

        sig_enable = 0;
        signal_in = 0;

        @(posedge clk_ref); #1;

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
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
