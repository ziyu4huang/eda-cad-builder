`timescale 1ns/1ps

module tb_pulse_width_meas;

    reg clk;
    reg rst;
    reg signal_in;
    wire [15:0] pulse_width;
    wire pulse_valid;

    pulse_width_meas uut (
        .clk(clk),
        .rst(rst),
        .signal_in(signal_in),
        .pulse_width(pulse_width),
        .pulse_valid(pulse_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Synchronizer delay: rising/falling edges are detected 2 cycles after signal change.
    // pulse_valid appears 1 cycle after falling edge detection.
    // So total delay from signal_in falling to pulse_valid = 3 cycles.

    // Task to generate a pulse of given width (in clk cycles) and wait for result
    task generate_pulse;
        input [15:0] width;
        input [15:0] expected_width;
        input [255:0] test_desc;
        integer w;
        begin
            // Generate rising edge
            @(posedge clk); #1;
            signal_in = 1;

            // Hold high for 'width' cycles
            for (w = 0; w < width; w = w + 1) begin
                @(posedge clk); #1;
            end

            // Generate falling edge
            signal_in = 0;

            // Wait for synchronizer delay + pulse_valid (about 4 cycles)
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;

            // Check result
            test_num = test_num + 1;
            if (pulse_width === expected_width) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - width=%0d (exp %0d)",
                         test_num, test_desc, pulse_width, expected_width);
            end
        end
    endtask

    // Task that waits for pulse_valid
    task wait_for_valid;
        integer timeout;
        begin
            timeout = 0;
            while (pulse_valid !== 1'b1 && timeout < 100) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Pulse Width Measurement Unit...");

        // Initialize
        rst = 1;
        signal_in = 0;

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (pulse_width === 16'd0 && pulse_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - pw=%0d pv=%b", test_num, pulse_width, pulse_valid);
        end

        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Pulse width of 1 cycle
        generate_pulse(16'd1, 16'd1, "Width 1");

        // Test 2: Pulse width of 2 cycles
        generate_pulse(16'd2, 16'd2, "Width 2");

        // Test 3: Pulse width of 5 cycles
        generate_pulse(16'd5, 16'd5, "Width 5");

        // Test 4: Pulse width of 10 cycles
        generate_pulse(16'd10, 16'd10, "Width 10");

        // Test 5: Pulse width of 50 cycles
        generate_pulse(16'd50, 16'd50, "Width 50");

        // Test 6: Pulse width of 100 cycles
        generate_pulse(16'd100, 16'd100, "Width 100");

        // Test 7: Pulse width of 3 cycles
        generate_pulse(16'd3, 16'd3, "Width 3");

        // Test 8: pulse_valid should be 0 now (already consumed)
        test_num = test_num + 1;
        if (pulse_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: pulse_valid should be 0 between pulses", test_num);
        end

        // Test 9: pulse_width should hold last value
        test_num = test_num + 1;
        if (pulse_width === 16'd3) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: pulse_width should hold 3, got %0d", test_num, pulse_width);
        end

        // Test 10: Reset during active pulse
        @(posedge clk); #1;
        signal_in = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        test_num = test_num + 1;
        if (pulse_width === 16'd0 && pulse_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset during pulse - pw=%0d pv=%b",
                     test_num, pulse_width, pulse_valid);
        end

        signal_in = 0;
        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 11: Normal pulse after reset
        generate_pulse(16'd7, 16'd7, "Width 7 after reset");

        // Test 12: Pulse width of 200 cycles
        generate_pulse(16'd200, 16'd200, "Width 200");

        // Test 13: Back-to-back pulses
        @(posedge clk); #1;
        signal_in = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        signal_in = 0;
        // Wait for first pulse measurement
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        test_num = test_num + 1;
        if (pulse_width === 16'd4) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Back-to-back pulse 1 - width=%0d (exp 4)",
                     test_num, pulse_width);
        end

        // Second pulse immediately
        @(posedge clk); #1;
        signal_in = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        signal_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        test_num = test_num + 1;
        if (pulse_width === 16'd6) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Back-to-back pulse 2 - width=%0d (exp 6)",
                     test_num, pulse_width);
        end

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
