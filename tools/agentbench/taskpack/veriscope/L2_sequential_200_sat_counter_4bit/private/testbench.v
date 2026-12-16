`timescale 1ns/1ps

module tb_sat_counter_4bit;

    reg clk, rst, up, down;
    wire [3:0] count;

    sat_counter_4bit uut(.clk(clk), .rst(rst), .up(up), .down(down), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    integer i;

    initial begin
        // Reset
        rst = 1; up = 0; down = 0;
        #20;
        rst = 0;

        // After reset, count should be 0
        #1;
        if (count === 4'd0) begin
            $display("[PASS] After reset: count=%0d (expected 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: count=%0d (expected 0)", count);
            fail_count = fail_count + 1;
        end

        // === Test 1: Count up from 0 to 15 ===
        up = 1; down = 0;
        for (i = 1; i <= 15; i = i + 1) begin
            #10;
            if (count === i[3:0]) begin
                $display("[PASS] Count up: count=%0d (expected %0d)", count, i);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] Count up: count=%0d (expected %0d)", count, i);
                fail_count = fail_count + 1;
            end
        end

        // === Test 2: Saturate at 15 ===
        #10;
        if (count === 4'd15) begin
            $display("[PASS] Saturate at max: count=%0d (expected 15)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Saturate at max: count=%0d (expected 15)", count);
            fail_count = fail_count + 1;
        end

        // One more cycle at max
        #10;
        if (count === 4'd15) begin
            $display("[PASS] Still saturated: count=%0d (expected 15)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Still saturated: count=%0d (expected 15)", count);
            fail_count = fail_count + 1;
        end

        // === Test 3: Both up and down asserted (hold) ===
        up = 1; down = 1;
        #10;
        if (count === 4'd15) begin
            $display("[PASS] Both asserted at 15: count=%0d (holds at 15)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Both asserted at 15: count=%0d (expected 15)", count);
            fail_count = fail_count + 1;
        end

        // === Test 4: Count down from 15 to 0 ===
        up = 0; down = 1;
        for (i = 14; i >= 0; i = i - 1) begin
            #10;
            if (count === i[3:0]) begin
                $display("[PASS] Count down: count=%0d (expected %0d)", count, i);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] Count down: count=%0d (expected %0d)", count, i);
                fail_count = fail_count + 1;
            end
        end

        // === Test 5: Saturate at 0 ===
        #10;
        if (count === 4'd0) begin
            $display("[PASS] Saturate at min: count=%0d (expected 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Saturate at min: count=%0d (expected 0)", count);
            fail_count = fail_count + 1;
        end

        // One more cycle at min
        #10;
        if (count === 4'd0) begin
            $display("[PASS] Still saturated at 0: count=%0d (expected 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Still saturated at 0: count=%0d (expected 0)", count);
            fail_count = fail_count + 1;
        end

        // === Test 6: Both asserted at 0 (hold) ===
        up = 1; down = 1;
        #10;
        if (count === 4'd0) begin
            $display("[PASS] Both asserted at 0: count=%0d (holds at 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Both asserted at 0: count=%0d (expected 0)", count);
            fail_count = fail_count + 1;
        end

        // === Test 7: Neither asserted (hold) ===
        up = 0; down = 0;
        #10;
        if (count === 4'd0) begin
            $display("[PASS] Neither asserted: count=%0d (holds at 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Neither asserted: count=%0d (expected 0)", count);
            fail_count = fail_count + 1;
        end

        // === Test 8: Count up 5, then both asserted, then down 2 ===
        up = 1; down = 0;
        #10; #10; #10; #10; #10; // count up 5 times -> count=5
        if (count === 4'd5) begin
            $display("[PASS] Count up 5 from 0: count=%0d (expected 5)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Count up 5 from 0: count=%0d (expected 5)", count);
            fail_count = fail_count + 1;
        end

        up = 1; down = 1;
        #10;
        if (count === 4'd5) begin
            $display("[PASS] Both at 5: count=%0d (holds)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Both at 5: count=%0d (expected 5)", count);
            fail_count = fail_count + 1;
        end

        up = 0; down = 1;
        #10; #10; // count down 2 -> count=3
        if (count === 4'd3) begin
            $display("[PASS] Down 2 from 5: count=%0d (expected 3)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Down 2 from 5: count=%0d (expected 3)", count);
            fail_count = fail_count + 1;
        end

        // === Test 9: Reset mid-count ===
        rst = 1;
        #10;
        rst = 0; up = 0; down = 0;
        #1;
        if (count === 4'd0) begin
            $display("[PASS] Reset mid-count: count=%0d (expected 0)", count);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset mid-count: count=%0d (expected 0)", count);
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
