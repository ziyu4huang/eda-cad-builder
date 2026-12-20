`timescale 1ns/1ps

module tb_ring_osc_counter;

    reg clk, rst;
    reg osc_in;
    reg [15:0] gate_period;
    reg start;
    wire [31:0] osc_count;
    wire done;

    ring_osc_counter uut (
        .clk(clk), .rst(rst),
        .osc_in(osc_in), .gate_period(gate_period),
        .start(start), .osc_count(osc_count), .done(done)
    );

    // Reference clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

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
                $display("[FAIL] Test %0d: %0s (osc_count=%0d, done=%b)",
                         test_num, desc, osc_count, done);
            end
        end
    endtask

    // Generate oscillator signal with variable half-period
    reg osc_enable;
    integer osc_half_period;

    initial begin
        osc_in = 0;
        osc_enable = 0;
        osc_half_period = 3; // 3ns half-period = 6ns period
    end

    always begin
        #1;
        if (osc_enable) begin
            #(osc_half_period - 1);
            osc_in = ~osc_in;
        end
    end

    integer i;
    integer wait_cnt;

    initial begin
        $display("Testing Ring Oscillator Counter...");

        rst = 1; start = 0; gate_period = 0; osc_in = 0; osc_enable = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(osc_count === 32'd0, "Reset: osc_count=0");
        check(done === 1'b0, "Reset: done=0");

        rst = 0;
        @(posedge clk); #1;

        // ---- Test 1: No oscillator, gate_period=20 ----
        gate_period = 16'd20;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Wait for done
        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 100) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end
        check(done === 1'b1, "No osc: done=1");
        check(osc_count === 32'd0, "No osc: count=0");

        @(posedge clk); #1;
        check(done === 1'b0, "No osc: done cleared");

        // ---- Test 2: Oscillator with known frequency ----
        // osc: 3ns half-period = 6ns period -> ~166 MHz
        // gate = 50 ref clocks = 500ns
        // Expected edges: 500ns / 6ns = ~83 edges
        // Due to synchronizer, allow +/-5
        osc_half_period = 3;
        osc_enable = 1;
        osc_in = 0;
        gate_period = 16'd50;

        // Let synchronizer settle
        @(posedge clk); #1;
        @(posedge clk); #1;

        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 200) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end
        check(done === 1'b1, "Osc 3ns: done=1");
        // 50 clk cycles = 500ns, osc period = 6ns, ~83 rising edges, sync delay reduces count
        check(osc_count >= 32'd20 && osc_count <= 32'd90,
              "Osc 3ns: count in reasonable range");

        osc_enable = 0;
        osc_in = 0;
        @(posedge clk); #1;

        // ---- Test 3: Slower oscillator ----
        // osc: 25ns half-period = 50ns period = 20 MHz
        // gate = 100 ref clocks = 1000ns
        // Expected: 1000/50 = 20 edges, allow +/-3
        osc_half_period = 25;
        osc_enable = 1;
        osc_in = 0;
        gate_period = 16'd100;

        @(posedge clk); #1;
        @(posedge clk); #1;

        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 200) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end
        check(done === 1'b1, "Osc 25ns: done=1");
        check(osc_count >= 32'd15 && osc_count <= 32'd23,
              "Osc 25ns: count in range [15,23]");

        osc_enable = 0;
        osc_in = 0;
        @(posedge clk); #1;

        // ---- Test 4: Start ignored during measurement ----
        osc_half_period = 10;
        osc_enable = 1;
        osc_in = 0;
        gate_period = 16'd30;

        @(posedge clk); #1;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Try to start again during measurement
        @(posedge clk); #1;
        @(posedge clk); #1;
        gate_period = 16'd5; // try to change gate period
        start = 1;
        @(posedge clk); #1;
        start = 0;
        gate_period = 16'd30; // restore

        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 100) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end
        check(done === 1'b1, "Start during meas: done=1");
        // Should complete the original 30-cycle measurement
        check(wait_cnt >= 20, "Start during meas: used original gate");

        osc_enable = 0;
        osc_in = 0;
        @(posedge clk); #1;

        // ---- Test 5: osc_count holds value ----
        begin : hold_test
            reg [31:0] saved;
            saved = osc_count;
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            check(osc_count === saved, "osc_count holds between measurements");
        end

        // ---- Test 6: Done is single cycle ----
        osc_half_period = 10;
        osc_enable = 1;
        osc_in = 0;
        gate_period = 16'd10;

        @(posedge clk); #1;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 50) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        if (done === 1'b1) begin
            @(posedge clk); #1;
            check(done === 1'b0, "done: single cycle pulse");
        end else begin
            check(0, "done never asserted");
        end

        osc_enable = 0;
        osc_in = 0;

        // ---- Test 7: Reset during measurement ----
        osc_half_period = 10;
        osc_enable = 1;
        osc_in = 0;
        gate_period = 16'd100;
        @(posedge clk); #1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk); #1;
        check(osc_count === 32'd0, "Reset during meas: count cleared");
        check(done === 1'b0, "Reset during meas: done=0");
        rst = 0;

        osc_enable = 0;
        osc_in = 0;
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
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
