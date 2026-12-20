`timescale 1ns/1ps

module tb_clk_div2;

    reg clk, rst;
    wire clk_out;

    clk_div2 uut(.clk(clk), .rst(rst), .clk_out(clk_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    reg prev_clk_out;
    integer toggle_count;

    initial begin
        // Reset
        rst = 1;
        #20;
        rst = 0;

        // After reset, clk_out should be 0
        #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: clk_out=%b, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // Wait for first posedge after reset, clk_out should toggle to 1
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 after 1st posedge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after 1st posedge, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // 2nd posedge, clk_out should toggle to 0
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 after 2nd posedge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after 2nd posedge, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // 3rd posedge, clk_out should toggle to 1
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 after 3rd posedge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after 3rd posedge, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // 4th posedge, clk_out should toggle to 0
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 after 4th posedge");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after 4th posedge, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // Verify toggling for 16 more cycles
        toggle_count = 0;
        prev_clk_out = clk_out;
        repeat (16) begin
            @(posedge clk); #1;
            if (clk_out !== prev_clk_out) begin
                toggle_count = toggle_count + 1;
            end
            prev_clk_out = clk_out;
        end

        if (toggle_count == 16) begin
            $display("[PASS] clk_out toggled on all 16 posedge clk cycles");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out toggled %0d/16 times", toggle_count);
            fail_count = fail_count + 1;
        end

        // Test reset during operation
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after reset, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // Hold reset for another cycle
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 held during reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b during reset, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        rst = 0;

        // Should resume toggling after reset released
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 resumes toggling after reset release");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after reset release, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 continues toggling");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // Verify period: measure time between rising edges of clk_out
        // clk period = 10ns, so clk_out period should be 20ns
        @(posedge clk_out);
        begin : period_check
            time t1, t2;
            t1 = $time;
            @(posedge clk_out);
            t2 = $time;
            if ((t2 - t1) == 20) begin
                $display("[PASS] clk_out period = 20ns (2x input period)");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] clk_out period = %0t ns, expected 20ns", t2 - t1);
                fail_count = fail_count + 1;
            end
        end

        // Verify duty cycle: high time should equal low time (10ns each)
        @(posedge clk_out);
        begin : duty_check
            time t_rise, t_fall;
            t_rise = $time;
            @(negedge clk_out);
            t_fall = $time;
            if ((t_fall - t_rise) == 10) begin
                $display("[PASS] clk_out high time = 10ns (50%% duty cycle)");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] clk_out high time = %0t ns, expected 10ns", t_fall - t_rise);
                fail_count = fail_count + 1;
            end
        end

        #10;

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
