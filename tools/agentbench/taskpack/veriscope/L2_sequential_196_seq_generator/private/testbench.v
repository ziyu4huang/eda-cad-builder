`timescale 1ns/1ps

module tb_seq_generator;

    reg clk, rst;
    wire [3:0] value;

    seq_generator uut(.clk(clk), .rst(rst), .value(value));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    // Expected sequence: 1, 2, 4, 8, 4, 2, 1, 2, 4, 8, 4, 2, ...
    reg [3:0] expected_seq [0:5];

    initial begin
        expected_seq[0] = 4'd1;
        expected_seq[1] = 4'd2;
        expected_seq[2] = 4'd4;
        expected_seq[3] = 4'd8;
        expected_seq[4] = 4'd4;
        expected_seq[5] = 4'd2;
    end

    integer i;

    initial begin
        // Reset
        rst = 1;
        #20;
        rst = 0;

        // After reset, value should be 1
        #1;
        if (value === 4'd1) begin
            $display("[PASS] After reset: value=%0d, expected=1", value);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: value=%0d, expected=1", value);
            fail_count = fail_count + 1;
        end

        // Run for 2 full periods (12 cycles) and verify each value
        for (i = 1; i < 12; i = i + 1) begin
            #10;
            if (value === expected_seq[i % 6]) begin
                $display("[PASS] Cycle %0d: value=%0d, expected=%0d", i, value, expected_seq[i % 6]);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] Cycle %0d: value=%0d, expected=%0d", i, value, expected_seq[i % 6]);
                fail_count = fail_count + 1;
            end
        end

        // Test reset mid-sequence (currently at state that just output index 11%6=5 => value=2, next would be 1)
        // Advance one more cycle to get to value=1
        #10;
        // Now advance a couple more to get mid-sequence
        #10; // value=2
        #10; // value=4
        rst = 1;
        #10;
        rst = 0;
        #1;
        if (value === 4'd1) begin
            $display("[PASS] Reset mid-sequence: value=%0d, expected=1", value);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset mid-sequence: value=%0d, expected=1", value);
            fail_count = fail_count + 1;
        end

        // Verify sequence continues correctly after reset
        #10;
        if (value === 4'd2) begin
            $display("[PASS] After mid-reset, next value=%0d, expected=2", value);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset, next value=%0d, expected=2", value);
            fail_count = fail_count + 1;
        end

        #10;
        if (value === 4'd4) begin
            $display("[PASS] After mid-reset, next value=%0d, expected=4", value);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After mid-reset, next value=%0d, expected=4", value);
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
