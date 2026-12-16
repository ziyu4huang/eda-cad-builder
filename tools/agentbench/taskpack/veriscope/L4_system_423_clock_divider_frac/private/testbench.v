`timescale 1ns/1ps

module tb_frac_clk_div;

    reg clk, rst;
    reg [7:0] div_int;
    reg div_frac;
    wire clk_out;

    frac_clk_div uut (
        .clk(clk), .rst(rst),
        .div_int(div_int), .div_frac(div_frac),
        .clk_out(clk_out)
    );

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
                $display("[FAIL] Test %0d: %0s", test_num, desc);
            end
        end
    endtask

    // Count clk_out toggles and measure periods
    integer toggle_count;
    integer clk_count;
    integer period_start;
    integer last_edge_time;
    integer half_periods [0:31];
    integer hp_idx;

    initial begin
        toggle_count = 0;
        hp_idx = 0;
        last_edge_time = 0;
    end

    integer i;

    initial begin
        $display("Testing Fractional Clock Divider...");

        rst = 1; div_int = 8'd2; div_frac = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(clk_out === 1'b0, "Reset: clk_out=0");

        rst = 0;

        // ---- Test 1: div_int=1, div_frac=0 -> toggle every 1 clock ----
        // Period = 2 clocks = divide-by-2
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd1; div_frac = 0;

        // Run for 20 clocks, count toggles
        toggle_count = 0;
        begin : test1_block
            reg prev_clk_out;
            prev_clk_out = clk_out;
            for (i = 0; i < 20; i = i + 1) begin
                @(posedge clk); #1;
                if (clk_out !== prev_clk_out) begin
                    toggle_count = toggle_count + 1;
                end
                prev_clk_out = clk_out;
            end
        end
        // With div=1, should toggle every clock, so 20 toggles in 20 clocks
        check(toggle_count == 20, "div=1,frac=0: 20 toggles in 20 clks");

        // ---- Test 2: div_int=2, div_frac=0 -> toggle every 2 clocks ----
        // Period = 4 clocks = divide-by-4
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd2; div_frac = 0;

        toggle_count = 0;
        begin : test2_block
            reg prev_clk_out;
            prev_clk_out = clk_out;
            for (i = 0; i < 40; i = i + 1) begin
                @(posedge clk); #1;
                if (clk_out !== prev_clk_out) begin
                    toggle_count = toggle_count + 1;
                end
                prev_clk_out = clk_out;
            end
        end
        // div=2: toggle every 2 clocks, 40/2=20 toggles
        check(toggle_count == 20, "div=2,frac=0: 20 toggles in 40 clks");

        // ---- Test 3: div_int=5, div_frac=0 -> toggle every 5 clocks ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd5; div_frac = 0;

        toggle_count = 0;
        begin : test3_block
            reg prev_clk_out;
            prev_clk_out = clk_out;
            for (i = 0; i < 100; i = i + 1) begin
                @(posedge clk); #1;
                if (clk_out !== prev_clk_out) begin
                    toggle_count = toggle_count + 1;
                end
                prev_clk_out = clk_out;
            end
        end
        // div=5: toggle every 5 clocks, 100/5=20 toggles
        check(toggle_count == 20, "div=5,frac=0: 20 toggles in 100 clks");

        // ---- Test 4: div_int=2, div_frac=1 -> alternates 2 and 3 clocks ----
        // Average period = 5 clocks
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd2; div_frac = 1;

        // Measure half-period pattern
        hp_idx = 0;
        begin : test4_block
            reg prev_clk_out;
            integer cycle_count;
            prev_clk_out = clk_out;
            cycle_count = 0;
            for (i = 0; i < 50; i = i + 1) begin
                @(posedge clk); #1;
                cycle_count = cycle_count + 1;
                if (clk_out !== prev_clk_out) begin
                    if (hp_idx < 32) begin
                        half_periods[hp_idx] = cycle_count;
                        hp_idx = hp_idx + 1;
                    end
                    cycle_count = 0;
                end
                prev_clk_out = clk_out;
            end
        end

        // Check that after transient, we get alternating half-periods summing to 2*div_int+1=5
        // Skip the first pair (transient) and check from hp[2] onwards
        if (hp_idx >= 6) begin
            check(half_periods[2] + half_periods[3] == 5,
                  "div=2,frac=1: hp[2]+hp[3]=5");
            check(half_periods[4] + half_periods[5] == 5,
                  "div=2,frac=1: hp[4]+hp[5]=5");
        end else begin
            check(0, "div=2,frac=1: not enough toggles");
        end

        // ---- Test 5: div_int=4, div_frac=1 -> alternates 4 and 5 clocks ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd4; div_frac = 1;

        hp_idx = 0;
        begin : test5_block
            reg prev_clk_out;
            integer cycle_count;
            prev_clk_out = clk_out;
            cycle_count = 0;
            for (i = 0; i < 100; i = i + 1) begin
                @(posedge clk); #1;
                cycle_count = cycle_count + 1;
                if (clk_out !== prev_clk_out) begin
                    if (hp_idx < 32) begin
                        half_periods[hp_idx] = cycle_count;
                        hp_idx = hp_idx + 1;
                    end
                    cycle_count = 0;
                end
                prev_clk_out = clk_out;
            end
        end

        if (hp_idx >= 6) begin
            check(half_periods[2] + half_periods[3] == 9,
                  "div=4,frac=1: hp[2]+hp[3]=9");
            check(half_periods[4] + half_periods[5] == 9,
                  "div=4,frac=1: hp[4]+hp[5]=9");
        end else begin
            check(0, "div=4,frac=1: not enough toggles");
        end

        // ---- Test 6: Reset during operation ----
        div_int = 8'd3; div_frac = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(clk_out === 1'b0, "Reset during op: clk_out=0");
        rst = 0;
        @(posedge clk); #1;

        // ---- Test 7: div_int=1, div_frac=1 -> alternates 1 and 2 clocks ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        div_int = 8'd1; div_frac = 1;

        hp_idx = 0;
        begin : test7_block
            reg prev_clk_out;
            integer cycle_count;
            prev_clk_out = clk_out;
            cycle_count = 0;
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk); #1;
                cycle_count = cycle_count + 1;
                if (clk_out !== prev_clk_out) begin
                    if (hp_idx < 32) begin
                        half_periods[hp_idx] = cycle_count;
                        hp_idx = hp_idx + 1;
                    end
                    cycle_count = 0;
                end
                prev_clk_out = clk_out;
            end
        end

        if (hp_idx >= 6) begin
            check(half_periods[2] + half_periods[3] == 3,
                  "div=1,frac=1: hp[2]+hp[3]=3");
        end else begin
            check(0, "div=1,frac=1: not enough toggles");
        end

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
