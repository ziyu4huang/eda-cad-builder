`timescale 1ns/1ps

module tb_pixel_pipeline;

    reg clk, rst;
    reg [7:0] pixel_in;
    reg valid_in;
    reg signed [7:0] brightness_offset;
    reg [7:0] threshold;
    wire [7:0] pixel_out;
    wire valid_out;

    pixel_pipeline uut (
        .clk(clk), .rst(rst),
        .pixel_in(pixel_in), .valid_in(valid_in),
        .brightness_offset(brightness_offset),
        .threshold(threshold),
        .pixel_out(pixel_out), .valid_out(valid_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_output;
        input [7:0] exp_pixel;
        input exp_valid;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (pixel_out !== exp_pixel || valid_out !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pixel_out=%0d (exp %0d), valid_out=%b (exp %b)",
                         test_num, desc, pixel_out, exp_pixel, valid_out, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task send_pixel;
        input [7:0] pix;
        input signed [7:0] offset;
        input [7:0] thresh;
        begin
            pixel_in = pix;
            brightness_offset = offset;
            threshold = thresh;
            valid_in = 1;
            @(posedge clk);
            #1;
            valid_in = 0;
            pixel_in = 0;
            brightness_offset = 0;
            threshold = 0;
        end
    endtask

    initial begin
        $display("Testing Pixel Processing Pipeline...");

        rst = 1; pixel_in = 0; valid_in = 0;
        brightness_offset = 0; threshold = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Check reset state
        check_output(8'd0, 1'b0, "Reset state");

        // Test 2: pixel=100, offset=+20=120, threshold=100 -> 120>=100 -> 255
        send_pixel(8'd100, 8'sd20, 8'd100);
        // Wait 2 more cycles for pipeline (already waited 1 in send_pixel)
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "100+20=120>=100 -> 255");

        @(posedge clk); #1;
        check_output(8'd0, 1'b0, "valid deasserted");

        // Test 3: pixel=50, offset=+10=60, threshold=128 -> 60<128 -> 0
        send_pixel(8'd50, 8'sd10, 8'd128);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "50+10=60<128 -> 0");
        @(posedge clk); #1;

        // Test 4: Negative offset clamping: pixel=10, offset=-20 -> clamp to 0, threshold=0 -> 0>=0 -> 255
        send_pixel(8'd10, -8'sd20, 8'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "10-20=clamp(0)>=0 -> 255");
        @(posedge clk); #1;

        // Test 5: Positive overflow clamping: pixel=250, offset=+20 -> clamp to 255, threshold=200 -> 255>=200 -> 255
        send_pixel(8'd250, 8'sd20, 8'd200);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "250+20=clamp(255)>=200 -> 255");
        @(posedge clk); #1;

        // Test 6: pixel=100, offset=-50=50, threshold=51 -> 50<51 -> 0
        send_pixel(8'd100, -8'sd50, 8'd51);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "100-50=50<51 -> 0");
        @(posedge clk); #1;

        // Test 7: pixel=100, offset=-50=50, threshold=50 -> 50>=50 -> 255
        send_pixel(8'd100, -8'sd50, 8'd50);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "100-50=50>=50 -> 255");
        @(posedge clk); #1;

        // Test 8: pixel=0, offset=0=0, threshold=0 -> 0>=0 -> 255
        send_pixel(8'd0, 8'sd0, 8'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "0+0=0>=0 -> 255");
        @(posedge clk); #1;

        // Test 9: pixel=0, offset=0=0, threshold=1 -> 0<1 -> 0
        send_pixel(8'd0, 8'sd0, 8'd1);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "0+0=0<1 -> 0");
        @(posedge clk); #1;

        // Test 10: pixel=255, offset=0=255, threshold=255 -> 255>=255 -> 255
        send_pixel(8'd255, 8'sd0, 8'd255);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "255+0=255>=255 -> 255");
        @(posedge clk); #1;

        // Test 11: pixel=0, offset=-128 -> clamp 0, threshold=1 -> 0<1 -> 0
        send_pixel(8'd0, -8'sd128, 8'd1);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "0-128=clamp(0)<1 -> 0");
        @(posedge clk); #1;

        // Test 12: pixel=200, offset=+127=327->clamp 255, threshold=255 -> 255>=255 -> 255
        send_pixel(8'd200, 8'sd127, 8'd255);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "200+127=clamp(255)>=255 -> 255");
        @(posedge clk); #1;

        // Test 13-15: Back-to-back pipeline test
        // Feed three consecutive pixels
        pixel_in = 8'd100; brightness_offset = 8'sd10; threshold = 8'd50; valid_in = 1;
        @(posedge clk); #1;
        pixel_in = 8'd30; brightness_offset = -8'sd10; threshold = 8'd30; valid_in = 1;
        @(posedge clk); #1;
        pixel_in = 8'd200; brightness_offset = 8'sd0; threshold = 8'd201; valid_in = 1;
        @(posedge clk); #1;
        valid_in = 0; pixel_in = 0; brightness_offset = 0; threshold = 0;
        // First result: 100+10=110 >= 50 -> 255
        check_output(8'd255, 1'b1, "Pipeline: 100+10>=50 -> 255");

        @(posedge clk); #1;
        // Second result: 30-10=20 >= 30? No -> 0
        check_output(8'd0, 1'b1, "Pipeline: 30-10=20<30 -> 0");

        @(posedge clk); #1;
        // Third result: 200+0=200 >= 201? No -> 0
        check_output(8'd0, 1'b1, "Pipeline: 200+0=200<201 -> 0");

        @(posedge clk); #1;
        check_output(8'd0, 1'b0, "Pipeline: valid deasserted");

        // Test 16: Reset mid-pipeline
        pixel_in = 8'd128; brightness_offset = 8'sd0; threshold = 8'd64; valid_in = 1;
        @(posedge clk); #1;
        valid_in = 0;
        rst = 1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b0, "Reset clears pipeline");
        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b0, "No output after reset");

        // Test 17: pixel=128, offset=-128 -> clamp 0, threshold=0 -> 0>=0 -> 255
        send_pixel(8'd128, -8'sd128, 8'd0);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "128-128=0>=0 -> 255");
        @(posedge clk); #1;

        // Test 18: pixel=1, offset=-1=0, threshold=1 -> 0<1 -> 0
        send_pixel(8'd1, -8'sd1, 8'd1);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "1-1=0<1 -> 0");
        @(posedge clk); #1;

        // Test 19: pixel=127, offset=+1=128, threshold=128 -> 128>=128 -> 255
        send_pixel(8'd127, 8'sd1, 8'd128);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd255, 1'b1, "127+1=128>=128 -> 255");
        @(posedge clk); #1;

        // Test 20: pixel=127, offset=+1=128, threshold=129 -> 128<129 -> 0
        send_pixel(8'd127, 8'sd1, 8'd129);
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_output(8'd0, 1'b1, "127+1=128<129 -> 0");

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

    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
