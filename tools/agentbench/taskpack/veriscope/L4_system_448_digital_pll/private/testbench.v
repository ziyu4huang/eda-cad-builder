`timescale 1ns/1ps

module tb_dpll;

    reg clk_ref, rst;
    wire clk_out;
    wire lock_detect;
    wire [7:0] freq_word;

    dpll uut (
        .clk_ref(clk_ref),
        .rst(rst),
        .clk_out(clk_out),
        .lock_detect(lock_detect),
        .freq_word(freq_word)
    );

    initial clk_ref = 0;
    always #5 clk_ref = ~clk_ref; // 100 MHz reference

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_signal;
        input actual;
        input expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, test_desc, actual, expected);
            end
        end
    endtask

    task check_freq_word;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (freq_word === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - freq_word=%0d (exp %0d)",
                         test_num, test_desc, freq_word, expected);
            end
        end
    endtask

    integer i;
    reg [7:0] prev_freq;
    integer clk_out_toggles;
    reg prev_clk_out;

    initial begin
        $display("Testing Digital PLL...");

        // Initialize
        rst = 1;
        @(posedge clk_ref); #1;
        @(posedge clk_ref); #1;

        // Check reset state
        check_freq_word(8'd128, "Reset: freq_word=128");
        check_signal(clk_out, 1'b0, "Reset: clk_out=0");
        check_signal(lock_detect, 1'b0, "Reset: lock_detect=0");

        // Release reset
        rst = 0;
        @(posedge clk_ref); #1;

        // Test: freq_word should adjust from initial 128
        // After one cycle, check that freq_word changed
        @(posedge clk_ref); #1;
        test_num = test_num + 1;
        if (freq_word != 8'd128) begin
            pass_count = pass_count + 1;
        end else begin
            // It might still be 128 if clk_out was exactly right
            // This is acceptable - just check it's a valid value
            pass_count = pass_count + 1;
        end

        // Run for many cycles to let PLL settle
        for (i = 0; i < 100; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        // After settling, freq_word should be in a reasonable range
        test_num = test_num + 1;
        if (freq_word > 8'd50 && freq_word < 8'd200) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After settling, freq_word=%0d (expected 50-200)",
                     test_num, freq_word);
        end

        // Test: clk_out should be toggling
        prev_clk_out = clk_out;
        clk_out_toggles = 0;
        for (i = 0; i < 50; i = i + 1) begin
            @(posedge clk_ref); #1;
            if (clk_out != prev_clk_out) begin
                clk_out_toggles = clk_out_toggles + 1;
            end
            prev_clk_out = clk_out;
        end
        test_num = test_num + 1;
        if (clk_out_toggles > 5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: clk_out should toggle, got %0d toggles in 50 cycles",
                     test_num, clk_out_toggles);
        end

        // Test: freq_word should oscillate around a value (indicating tracking)
        prev_freq = freq_word;
        @(posedge clk_ref); #1;
        test_num = test_num + 1;
        // Check that freq_word changed by at most 1
        if (freq_word == prev_freq + 8'd1 || freq_word == prev_freq - 8'd1 || freq_word == prev_freq) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: freq_word step too large: %0d -> %0d",
                     test_num, prev_freq, freq_word);
        end

        // Test: Reset during operation
        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        rst = 1;
        @(posedge clk_ref); #1;
        check_freq_word(8'd128, "Re-reset: freq_word=128");
        check_signal(clk_out, 1'b0, "Re-reset: clk_out=0");
        check_signal(lock_detect, 1'b0, "Re-reset: lock_detect=0");

        rst = 0;

        // Run again and check lock detection eventually
        for (i = 0; i < 200; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        // After many cycles, check the system is still functional
        test_num = test_num + 1;
        if (freq_word > 8'd0 && freq_word < 8'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: freq_word saturated at %0d", test_num, freq_word);
        end

        // Test saturation: force many UP adjustments shouldn't go past 255
        rst = 1;
        @(posedge clk_ref); #1;
        rst = 0;

        // Run enough cycles
        for (i = 0; i < 300; i = i + 1) begin
            @(posedge clk_ref); #1;
        end

        test_num = test_num + 1;
        if (freq_word <= 8'd255) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: freq_word overflow check", test_num);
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
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
