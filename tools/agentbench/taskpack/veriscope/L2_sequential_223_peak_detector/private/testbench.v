`timescale 1ns/1ps

module tb_peak_detector;

    reg clk, rst, valid;
    reg [7:0] data_in;
    wire [7:0] peak_val;
    wire peak_detected;

    peak_detector uut(.clk(clk), .rst(rst), .data_in(data_in), .valid(valid),
                       .peak_val(peak_val), .peak_detected(peak_detected));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; valid = 0; data_in = 8'd0;
        #20;
        rst = 0;

        // After reset, no peak detected
        #10;
        if (peak_detected === 1'b0 && peak_val === 8'd0) begin
            $display("[PASS] No peak after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: peak_detected=%b, peak_val=%0d", peak_detected, peak_val);
            fail_count = fail_count + 1;
        end

        // Feed 10 (first sample, prev was 0, rising)
        valid = 1; data_in = 8'd10;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on first sample 10 (rising from 0)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 10", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 30 (rising: 10->30)
        data_in = 8'd30;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 30 (still rising)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 30", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 50 (rising: 30->50)
        data_in = 8'd50;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 50 (still rising)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 50", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 40 (falling: 50->40, peak at 50!)
        data_in = 8'd40;
        #10;
        if (peak_detected === 1'b1 && peak_val === 8'd50) begin
            $display("[PASS] Peak detected at 50 (sequence: 30->50->40)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b, peak_val=%0d, expected peak at 50", peak_detected, peak_val);
            fail_count = fail_count + 1;
        end

        // Feed 20 (still falling: 40->20, no new peak)
        data_in = 8'd20;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 20 (still falling)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 20", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 60 (rising: 20->60)
        data_in = 8'd60;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 60 (rising)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 60", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 70 (rising: 60->70)
        data_in = 8'd70;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 70 (still rising)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 70", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 50 (falling: 70->50, peak at 70!)
        data_in = 8'd50;
        #10;
        if (peak_detected === 1'b1 && peak_val === 8'd70) begin
            $display("[PASS] Peak detected at 70 (sequence: 60->70->50)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b, peak_val=%0d, expected peak at 70", peak_detected, peak_val);
            fail_count = fail_count + 1;
        end

        // Feed 50 (equal: 50->50, no direction change)
        data_in = 8'd50;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on equal sample 50->50");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on equal sample", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 30 (falling: 50->30, no peak since was_rising is 0)
        data_in = 8'd30;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 30 (was not rising before)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 30", peak_detected);
            fail_count = fail_count + 1;
        end

        // Test valid=0: feed data but no peak detection
        valid = 0; data_in = 8'd100;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak when valid=0");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b when valid=0", peak_detected);
            fail_count = fail_count + 1;
        end

        // Resume with valid=1: feed 80 (rising from prev_data=30)
        valid = 1; data_in = 8'd80;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on sample 80 (rising from 30)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on sample 80", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 60 (falling: 80->60, peak at 80!)
        data_in = 8'd60;
        #10;
        if (peak_detected === 1'b1 && peak_val === 8'd80) begin
            $display("[PASS] Peak detected at 80 (sequence: 30->80->60)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b, peak_val=%0d, expected peak at 80", peak_detected, peak_val);
            fail_count = fail_count + 1;
        end

        // Test reset mid-operation
        rst = 1;
        #10;
        rst = 0;
        if (peak_detected === 1'b0 && peak_val === 8'd0) begin
            $display("[PASS] peak_val=0, peak_detected=0 after mid-operation reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: peak_detected=%b, peak_val=%0d", peak_detected, peak_val);
            fail_count = fail_count + 1;
        end

        // Feed 100 after reset (rising from 0)
        data_in = 8'd100;
        #10;
        if (peak_detected === 1'b0) begin
            $display("[PASS] No peak on post-reset sample 100 (rising)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b on post-reset sample", peak_detected);
            fail_count = fail_count + 1;
        end

        // Feed 50 (falling: 100->50, peak at 100!)
        data_in = 8'd50;
        #10;
        if (peak_detected === 1'b1 && peak_val === 8'd100) begin
            $display("[PASS] Peak detected at 100 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] peak_detected=%b, peak_val=%0d, expected peak at 100", peak_detected, peak_val);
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
