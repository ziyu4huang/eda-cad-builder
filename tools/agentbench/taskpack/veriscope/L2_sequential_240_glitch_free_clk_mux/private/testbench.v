`timescale 1ns/1ps

module tb_glitch_free_clk_mux;

    reg clk0, clk1, rst, sel;
    wire clk_out;

    glitch_free_clk_mux uut(.clk0(clk0), .clk1(clk1), .rst(rst),
                              .sel(sel), .clk_out(clk_out));

    // clk0: period 10ns (same as standard)
    initial clk0 = 0;
    always #5 clk0 = ~clk0;

    // clk1: period 10ns, phase shifted by 3ns
    initial clk1 = 0;
    initial #3 forever #5 clk1 = ~clk1;

    integer pass_count = 0;
    integer fail_count = 0;

    // Track clk_out transitions for glitch detection
    integer rise_count;
    integer fall_count;
    reg prev_clk_out;
    reg monitoring;

    initial begin
        rise_count = 0;
        fall_count = 0;
        prev_clk_out = 0;
        monitoring = 0;
    end

    always @(clk_out) begin
        if (monitoring) begin
            if (clk_out && !prev_clk_out) rise_count = rise_count + 1;
            if (!clk_out && prev_clk_out) fall_count = fall_count + 1;
        end
        prev_clk_out = clk_out;
    end

    task check_val;
        input exp_val;
        input [255:0] msg;
        begin
            if (clk_out === exp_val) begin
                $display("[PASS] %0s: clk_out=%b", msg, clk_out);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: clk_out=%b (exp %b)", msg, clk_out, exp_val);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; sel = 0;
        #25;
        rst = 0;

        // ====== Test 1: After reset, clk_out follows clk0 ======
        // Wait for clk0 rising edge
        @(posedge clk0); #1;
        check_val(1'b1, "sel=0: clk_out high when clk0 high");

        @(negedge clk0); #1;
        check_val(1'b0, "sel=0: clk_out low when clk0 low");

        @(posedge clk0); #1;
        check_val(1'b1, "sel=0: clk_out follows clk0 rising");

        // ====== Test 2: Count edges with sel=0 (should follow clk0) ======
        monitoring = 1;
        rise_count = 0;
        fall_count = 0;

        // Run for 5 clk0 cycles (50ns)
        repeat(5) @(posedge clk0);
        #1;
        monitoring = 0;

        if (rise_count >= 4 && rise_count <= 5) begin
            $display("[PASS] sel=0: clk_out has %0d rising edges in 5 clk0 cycles", rise_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] sel=0: clk_out has %0d rising edges (exp 4-5)", rise_count);
            fail_count = fail_count + 1;
        end

        // ====== Test 3: Switch to clk1 (sel=1) ======
        // Change sel during low phase of clk0 for clean transition
        @(negedge clk0);
        #1;
        sel = 1;

        // Allow time for synchronizers to propagate (need falling edges of both clocks)
        // Wait for negedge clk0 (sel0_sync updates) then negedge clk1 (sel1_sync updates)
        @(negedge clk0);
        @(negedge clk1);
        #1;

        // Now clk1 should be active
        monitoring = 1;
        rise_count = 0;
        fall_count = 0;

        // Run for 5 clk1 cycles
        repeat(5) @(posedge clk1);
        #1;
        monitoring = 0;

        if (rise_count >= 4 && rise_count <= 5) begin
            $display("[PASS] sel=1: clk_out has %0d rising edges in 5 clk1 cycles", rise_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] sel=1: clk_out has %0d rising edges (exp 4-5)", rise_count);
            fail_count = fail_count + 1;
        end

        // ====== Test 4: Verify clk_out follows clk1 now ======
        @(posedge clk1); #1;
        check_val(1'b1, "sel=1: clk_out high when clk1 high");

        @(negedge clk1); #1;
        check_val(1'b0, "sel=1: clk_out low when clk1 low");

        // ====== Test 5: Switch back to clk0 (sel=0) ======
        @(negedge clk1);
        #1;
        sel = 0;

        // Wait for synchronizers
        @(negedge clk1);
        @(negedge clk0);
        #1;

        // Verify clk_out follows clk0 again
        @(posedge clk0); #1;
        check_val(1'b1, "sel=0 again: clk_out high when clk0 high");

        @(negedge clk0); #1;
        check_val(1'b0, "sel=0 again: clk_out low when clk0 low");

        // ====== Test 6: No glitch test ======
        // Switch sel and monitor that we don't get extra short pulses
        monitoring = 1;
        rise_count = 0;
        fall_count = 0;

        @(negedge clk0);
        #1;
        sel = 1;

        // Monitor for 10 cycles during and after switching
        repeat(10) @(posedge clk0);
        #1;
        monitoring = 0;

        // Should have roughly 10 edges (some from clk0, some from clk1 during transition)
        // Key check: rise_count should be close to fall_count (no extra glitch pulses)
        if (rise_count > 0 && (rise_count - fall_count <= 1) && (fall_count - rise_count <= 1)) begin
            $display("[PASS] no glitch: rise=%0d, fall=%0d (balanced)", rise_count, fall_count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] possible glitch: rise=%0d, fall=%0d", rise_count, fall_count);
            fail_count = fail_count + 1;
        end

        // ====== Test 7: Reset during operation ======
        rst = 1;
        @(negedge clk0);
        rst = 0;

        // After reset with sel=1, synchronizers settle: wait for negedge clk0 then negedge clk1
        @(negedge clk0);
        @(negedge clk1);
        #1;

        // After synchronizers settle with sel=1, clk1 should be selected
        @(posedge clk1); #1;
        check_val(1'b1, "after reset: clk1 selected (sel=1 settled)");

        @(negedge clk1); #1;
        check_val(1'b0, "after reset: clk_out follows clk1");

        #20;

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
