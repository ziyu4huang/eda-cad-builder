`timescale 1ns/1ps

module tb_debouncer_config;

    reg clk;
    reg rst;
    reg noisy_in;
    reg [7:0] delay_val;
    wire clean_out;

    debouncer_config uut (
        .clk(clk),
        .rst(rst),
        .noisy_in(noisy_in),
        .delay_val(delay_val),
        .clean_out(clean_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_output;
        input expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (clean_out === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - clean_out=%b, expected=%b (time=%0t)",
                         test_num, test_desc, clean_out, expected, $time);
            end
        end
    endtask

    task wait_clks;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk);
            end
        end
    endtask

    initial begin
        $display("Testing Debouncer with Configurable Delay...");

        // Initialize
        rst = 1;
        noisy_in = 0;
        delay_val = 8'd8;
        @(posedge clk); @(posedge clk);
        #1;
        check_output(1'b0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk);
        #1;
        check_output(1'b0, "After reset release");

        // Test 1: Input goes high and stays stable for delay_val cycles
        noisy_in = 1;
        wait_clks(5);
        #1;
        check_output(1'b0, "Before delay reached (5 cycles, need 8)");

        wait_clks(5);
        #1;
        check_output(1'b1, "After delay reached (10 cycles stable)");

        // Test 2: Input goes low and stays stable
        noisy_in = 0;
        wait_clks(5);
        #1;
        check_output(1'b1, "Low before delay (5 cycles)");

        wait_clks(5);
        #1;
        check_output(1'b0, "Low after delay (10 cycles)");

        // Test 3: Glitch that resets the counter
        noisy_in = 1;
        wait_clks(6);
        // Glitch back to 0 before reaching delay_val
        noisy_in = 0;
        @(posedge clk);
        #1;
        check_output(1'b0, "After glitch resets counter");

        // Now go high again and wait full delay
        noisy_in = 1;
        wait_clks(11);
        #1;
        check_output(1'b1, "Stable high after glitch recovery");

        // Test 4: Multiple glitches
        noisy_in = 0;
        wait_clks(3);
        #1; noisy_in = 1;  // glitch
        @(posedge clk);
        #1; noisy_in = 0;
        wait_clks(3);
        #1; noisy_in = 1;  // glitch
        @(posedge clk);
        #1; noisy_in = 0;
        wait_clks(3);
        #1;
        check_output(1'b1, "Still high after multiple glitches (never stable long enough to go low)");

        // Now let it stay low long enough
        noisy_in = 0;
        wait_clks(11);
        #1;
        check_output(1'b0, "Stable low after enough cycles");

        // Test 5: Change delay_val to a smaller value
        delay_val = 8'd2;
        noisy_in = 1;
        wait_clks(4);
        #1;
        check_output(1'b1, "Quick transition with delay=2");

        noisy_in = 0;
        wait_clks(4);
        #1;
        check_output(1'b0, "Quick low transition with delay=2");

        // Test 6: delay_val = 0 (immediate follow)
        delay_val = 8'd0;
        noisy_in = 1;
        wait_clks(2);
        #1;
        check_output(1'b1, "Immediate follow with delay=0 high");

        noisy_in = 0;
        wait_clks(2);
        #1;
        check_output(1'b0, "Immediate follow with delay=0 low");

        // Test 7: Large delay_val
        delay_val = 8'd20;
        noisy_in = 1;
        wait_clks(15);
        #1;
        check_output(1'b0, "Not yet stable (15 of 20 cycles)");

        wait_clks(7);
        #1;
        check_output(1'b1, "Stable after 22 cycles (delay=20)");

        // Test 8: Reset during counting
        noisy_in = 0;
        wait_clks(10);
        rst = 1;
        @(posedge clk);
        #1;
        check_output(1'b0, "Reset during operation");
        rst = 0;
        @(posedge clk);

        // Test 9: Input already matches output (no change needed)
        delay_val = 8'd8;
        noisy_in = 0;
        wait_clks(5);
        #1;
        check_output(1'b0, "Input matches output, no change");

        // Test 10: Rapid toggling should not change output
        noisy_in = 1;
        @(posedge clk);
        #1; noisy_in = 0;
        @(posedge clk);
        #1; noisy_in = 1;
        @(posedge clk);
        #1; noisy_in = 0;
        @(posedge clk);
        #1; noisy_in = 1;
        @(posedge clk);
        #1; noisy_in = 0;
        @(posedge clk);
        #1;
        check_output(1'b0, "Rapid toggling, output stays stable");

        // Test 11: Stable high after rapid toggling
        noisy_in = 1;
        wait_clks(11);
        #1;
        check_output(1'b1, "Stable high after toggling settled");

        // Test 12: Verify output stays high when input is high
        wait_clks(10);
        #1;
        check_output(1'b1, "Output remains high with stable input");

        // Test 13: delay_val = 1
        delay_val = 8'd1;
        noisy_in = 0;
        wait_clks(3);
        #1;
        check_output(1'b0, "Transition with delay=1");

        noisy_in = 1;
        wait_clks(3);
        #1;
        check_output(1'b1, "High transition with delay=1");

        // Test 14: Edge case - change delay_val while counting
        delay_val = 8'd10;
        noisy_in = 0;
        wait_clks(5);
        delay_val = 8'd3;  // lower the delay mid-count
        wait_clks(2);
        #1;
        // Counter was already past new threshold
        check_output(1'b0, "Delay changed mid-count");

        // Let it settle
        wait_clks(5);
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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
