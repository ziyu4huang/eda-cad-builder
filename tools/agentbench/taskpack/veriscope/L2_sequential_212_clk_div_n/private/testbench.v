`timescale 1ns/1ps

module tb_clk_div_n;

    reg clk, rst;
    wire clk_out;

    clk_div_n uut(.clk(clk), .rst(rst), .clk_out(clk_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;

    // Expected pattern for counter 0-5: clk_out = 1,1,1,0,0,0 repeating
    // After reset, counter=0, clk_out=1
    // After 1st posedge: counter=1, clk_out=1
    // After 2nd posedge: counter=2, clk_out=1
    // After 3rd posedge: counter=3, clk_out=0
    // After 4th posedge: counter=4, clk_out=0
    // After 5th posedge: counter=5, clk_out=0
    // After 6th posedge: counter=0, clk_out=1 (wrap)

    reg [0:0] expected_pattern [0:5];

    initial begin
        expected_pattern[0] = 1'b1;
        expected_pattern[1] = 1'b1;
        expected_pattern[2] = 1'b1;
        expected_pattern[3] = 1'b0;
        expected_pattern[4] = 1'b0;
        expected_pattern[5] = 1'b0;

        // Reset
        rst = 1;
        #20;
        rst = 0;

        // After reset, counter=0, clk_out should be 1
        #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 after reset (counter=0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: clk_out=%b, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // Verify first full period (6 posedges)
        // After posedge 1: counter=1, clk_out=1
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 at counter=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=1, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // After posedge 2: counter=2, clk_out=1
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 at counter=2");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=2, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // After posedge 3: counter=3, clk_out=0
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 at counter=3");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=3, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // After posedge 4: counter=4, clk_out=0
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 at counter=4");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=4, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // After posedge 5: counter=5, clk_out=0
        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 at counter=5");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=5, expected 0", clk_out);
            fail_count = fail_count + 1;
        end

        // After posedge 6: counter=0 (wrap), clk_out=1
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 at counter=0 (wrap)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=0 (wrap), expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        // Verify 5 more complete periods (30 posedges) using pattern check
        begin : pattern_loop
            integer period_ok;
            period_ok = 1;
            for (i = 0; i < 30; i = i + 1) begin
                @(posedge clk); #1;
                if (clk_out !== expected_pattern[(i + 1) % 6]) begin
                    $display("[FAIL] Pattern mismatch at cycle %0d: clk_out=%b, expected=%b",
                             i, clk_out, expected_pattern[(i + 1) % 6]);
                    period_ok = 0;
                end
            end
            if (period_ok) begin
                $display("[PASS] All 5 additional periods have correct pattern");
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
            end
        end

        // Verify output period using timing
        @(posedge clk_out);
        begin : period_timing
            time t1, t2;
            t1 = $time;
            @(posedge clk_out);
            t2 = $time;
            if ((t2 - t1) == 60) begin
                $display("[PASS] clk_out period = 60ns (6x input period of 10ns)");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] clk_out period = %0t ns, expected 60ns", t2 - t1);
                fail_count = fail_count + 1;
            end
        end

        // Verify 50% duty cycle: high time should be 30ns
        @(posedge clk_out);
        begin : duty_check
            time t_rise, t_fall;
            t_rise = $time;
            @(negedge clk_out);
            t_fall = $time;
            if ((t_fall - t_rise) == 30) begin
                $display("[PASS] clk_out high time = 30ns (50%% duty cycle)");
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] clk_out high time = %0t ns, expected 30ns", t_fall - t_rise);
                fail_count = fail_count + 1;
            end
        end

        // Test reset during operation
        @(posedge clk); #1;
        @(posedge clk); #1;  // Advance counter a few cycles
        rst = 1;
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 after mid-operation reset (counter=0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b after reset, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        rst = 0;

        // Verify pattern resumes correctly after reset
        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 at counter=1 after reset release");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=1 after reset, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        @(posedge clk); #1;
        if (clk_out === 1'b1) begin
            $display("[PASS] clk_out=1 at counter=2 after reset release");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=2 after reset, expected 1", clk_out);
            fail_count = fail_count + 1;
        end

        @(posedge clk); #1;
        if (clk_out === 1'b0) begin
            $display("[PASS] clk_out=0 at counter=3 after reset release");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] clk_out=%b at counter=3 after reset, expected 0", clk_out);
            fail_count = fail_count + 1;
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
