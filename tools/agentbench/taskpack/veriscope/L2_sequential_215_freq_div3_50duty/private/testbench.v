`timescale 1ns/1ps

module tb_freq_div3_50duty;

    reg clk, rst;
    wire clk_out;

    freq_div3_50duty uut(.clk(clk), .rst(rst), .clk_out(clk_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check_val;
        input expected;
        input [255:0] msg;
        begin
            if (clk_out === expected) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: clk_out=%b, expected %b", msg, clk_out, expected);
                fail_count = fail_count + 1;
            end
        end
    endtask

    integer rise_count;
    time t_rise1, t_rise2, t_fall1;
    time measured_period, measured_high;
    time t_start, t_now;

    initial begin
        // ====== Reset phase ======
        rst = 1;
        #20;
        // During reset, clk_out should be 0
        check_val(1'b0, "clk_out=0 during reset");

        @(posedge clk); #1;
        check_val(1'b0, "clk_out=0 during reset (after posedge)");

        // Release reset synchronous to posedge
        rst = 0;

        // ====== Let the circuit settle for a few cycles ======
        // After the startup transient, clk_out should have a steady pattern.
        // Wait for at least one full period to pass the initial transient.
        repeat (6) @(posedge clk);

        // ====== Period measurement ======
        // clk_out period should be 30ns (3x input period of 10ns)
        // Measure time between two consecutive rising edges of clk_out
        @(posedge clk_out);
        t_rise1 = $time;
        @(posedge clk_out);
        t_rise2 = $time;
        measured_period = t_rise2 - t_rise1;

        if (measured_period == 30) begin
            $display("[PASS] clk_out period = %0t ns (3x input)", measured_period);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out period = %0t ns, expected 30ns", measured_period);
            fail_count = fail_count + 1;
        end

        // ====== Second period measurement for consistency ======
        t_rise1 = $time;
        @(posedge clk_out);
        t_rise2 = $time;
        measured_period = t_rise2 - t_rise1;

        if (measured_period == 30) begin
            $display("[PASS] clk_out 2nd period = %0t ns (consistent)", measured_period);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out 2nd period = %0t ns, expected 30ns", measured_period);
            fail_count = fail_count + 1;
        end

        // ====== Duty cycle measurement ======
        // Measure high time: from rising edge to falling edge
        @(posedge clk_out);
        t_rise1 = $time;
        @(negedge clk_out);
        t_fall1 = $time;
        measured_high = t_fall1 - t_rise1;

        // Approximate 50% duty: high time should be 15ns (half of 30ns)
        if (measured_high == 15) begin
            $display("[PASS] clk_out high time = %0t ns (50%% duty)", measured_high);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out high time = %0t ns, expected 15ns", measured_high);
            fail_count = fail_count + 1;
        end

        // ====== Second duty cycle measurement ======
        @(posedge clk_out);
        t_rise1 = $time;
        @(negedge clk_out);
        t_fall1 = $time;
        measured_high = t_fall1 - t_rise1;

        if (measured_high == 15) begin
            $display("[PASS] clk_out 2nd high time = %0t ns (consistent 50%% duty)", measured_high);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out 2nd high time = %0t ns, expected 15ns", measured_high);
            fail_count = fail_count + 1;
        end

        // ====== Low time measurement ======
        // Low time should also be 15ns
        @(negedge clk_out);
        t_fall1 = $time;
        @(posedge clk_out);
        t_rise1 = $time;
        measured_high = t_rise1 - t_fall1;

        if (measured_high == 15) begin
            $display("[PASS] clk_out low time = %0t ns (confirms 50%% duty)", measured_high);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out low time = %0t ns, expected 15ns", measured_high);
            fail_count = fail_count + 1;
        end

        // ====== Count rising edges over 90ns (should see exactly 3 periods) ======
        // Use time-based measurement: count posedges within 90ns window
        rise_count = 0;
        @(posedge clk_out);
        t_start = $time;
        @(posedge clk_out); rise_count = rise_count + 1;
        @(posedge clk_out); rise_count = rise_count + 1;
        @(posedge clk_out); rise_count = rise_count + 1;
        t_now = $time - t_start;

        if (rise_count == 3 && t_now == 90) begin
            $display("[PASS] 3 rising edges in 90ns (correct frequency)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] %0d rising edges in %0t ns, expected 3 in 90ns", rise_count, t_now);
            fail_count = fail_count + 1;
        end

        // ====== Reset mid-operation ======
        rst = 1;
        @(posedge clk); #1;
        check_val(1'b0, "clk_out=0 after mid-operation reset");

        @(posedge clk); #1;
        check_val(1'b0, "clk_out=0 held during reset");

        rst = 0;

        // After releasing reset, let circuit stabilize and verify it resumes
        repeat (6) @(posedge clk);

        // Verify period again after reset
        @(posedge clk_out);
        t_rise1 = $time;
        @(posedge clk_out);
        t_rise2 = $time;
        measured_period = t_rise2 - t_rise1;

        if (measured_period == 30) begin
            $display("[PASS] clk_out period = %0t ns after reset recovery", measured_period);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out period = %0t ns after reset recovery, expected 30ns", measured_period);
            fail_count = fail_count + 1;
        end

        // Verify duty cycle after reset recovery
        @(posedge clk_out);
        t_rise1 = $time;
        @(negedge clk_out);
        t_fall1 = $time;
        measured_high = t_fall1 - t_rise1;

        if (measured_high == 15) begin
            $display("[PASS] clk_out high time = %0t ns after reset recovery", measured_high);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out high time = %0t ns after reset recovery, expected 15ns", measured_high);
            fail_count = fail_count + 1;
        end

        #30;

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
