`timescale 1ns/1ps

module tb_hysteresis_comp;

    reg clk, rst;
    reg [7:0] data_in, high_thresh, low_thresh;
    wire output_level;

    hysteresis_comp uut(.clk(clk), .rst(rst), .data_in(data_in),
                         .high_thresh(high_thresh), .low_thresh(low_thresh),
                         .output_level(output_level));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; data_in = 8'd0; high_thresh = 8'd200; low_thresh = 8'd100;
        #20;
        rst = 0;

        // After reset, output should be 0
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: output_level=%b, expected 0", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=50, below low_thresh=100, output stays 0
        data_in = 8'd50;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=50 (below low_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=50)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=120, in hysteresis zone (100 < 120 < 200), output holds 0
        data_in = 8'd120;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=120 (hysteresis, was 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=120, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=150, still in hysteresis zone, output holds 0
        data_in = 8'd150;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=150 (hysteresis, was 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=150, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=199, still in hysteresis zone, output holds 0
        data_in = 8'd199;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=199 (just below high_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=199)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=200, crosses high_thresh, output goes to 1
        data_in = 8'd200;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=200 (crosses high_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=200)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=220, above high_thresh, output stays 1
        data_in = 8'd220;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=220 (above high_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=220)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=150, in hysteresis zone, output holds 1
        data_in = 8'd150;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=150 (hysteresis, was 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=150, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=120, still in hysteresis zone, output holds 1
        data_in = 8'd120;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=120 (hysteresis, was 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=120, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=101, still in hysteresis zone, output holds 1
        data_in = 8'd101;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=101 (just above low_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=101)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=100, crosses low_thresh (<=), output goes to 0
        data_in = 8'd100;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=100 (crosses low_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=100)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=80, below low_thresh, output stays 0
        data_in = 8'd80;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=80 (below low_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=80)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=130, hysteresis zone, output holds 0
        data_in = 8'd130;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=130 (hysteresis, was 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=130, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=255, above high_thresh, output goes to 1
        data_in = 8'd255;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=255 (max value, above high_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=255)", output_level);
            fail_count = fail_count + 1;
        end

        // data_in=0, below low_thresh, output goes to 0
        data_in = 8'd0;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=0 (min value, below low_thresh)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=0)", output_level);
            fail_count = fail_count + 1;
        end

        // Test with different thresholds: high=50, low=20
        high_thresh = 8'd50; low_thresh = 8'd20;
        data_in = 8'd60;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with new thresholds (data_in=60 >= high=50)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=60, high=50)", output_level);
            fail_count = fail_count + 1;
        end

        // Hysteresis zone with new thresholds
        data_in = 8'd30;
        #10;
        if (output_level === 1'b1) begin
            $display("[PASS] output_level=1 with data_in=30 (hysteresis 20<30<50, was 1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 1 (data_in=30, hold)", output_level);
            fail_count = fail_count + 1;
        end

        // Cross below low_thresh
        data_in = 8'd10;
        #10;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 with data_in=10 (<= low=20)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b, expected 0 (data_in=10)", output_level);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        data_in = 8'd60;
        #10; // output goes to 1
        rst = 1;
        #10;
        rst = 0;
        if (output_level === 1'b0) begin
            $display("[PASS] output_level=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] output_level=%b after reset, expected 0", output_level);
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
