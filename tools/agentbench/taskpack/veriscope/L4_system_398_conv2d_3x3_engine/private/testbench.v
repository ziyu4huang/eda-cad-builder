`timescale 1ns/1ps

module tb_conv2d_3x3;

    reg clk;
    reg rst;
    reg [7:0] pixel_in;
    reg pixel_valid;
    reg signed [7:0] kernel_0, kernel_1, kernel_2;
    reg signed [7:0] kernel_3, kernel_4, kernel_5;
    reg signed [7:0] kernel_6, kernel_7, kernel_8;
    reg [7:0] img_width;
    wire signed [15:0] pixel_out;
    wire out_valid;

    conv2d_3x3 uut (
        .clk(clk),
        .rst(rst),
        .pixel_in(pixel_in),
        .pixel_valid(pixel_valid),
        .kernel_0(kernel_0), .kernel_1(kernel_1), .kernel_2(kernel_2),
        .kernel_3(kernel_3), .kernel_4(kernel_4), .kernel_5(kernel_5),
        .kernel_6(kernel_6), .kernel_7(kernel_7), .kernel_8(kernel_8),
        .img_width(img_width),
        .pixel_out(pixel_out),
        .out_valid(out_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input signed [15:0] actual;
        input signed [15:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0d, expected %0d",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    task check1;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    task send_pixel;
        input [7:0] pix;
        begin
            pixel_in = pix;
            pixel_valid = 1'b1;
            @(posedge clk);
            #1;
        end
    endtask

    task idle_cycle;
        begin
            pixel_valid = 1'b0;
            pixel_in = 8'd0;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing 3x3 Convolution Engine...");

        // Initialize
        rst = 1; pixel_in = 0; pixel_valid = 0;
        img_width = 8'd4;
        kernel_0 = 8'sd0; kernel_1 = 8'sd0; kernel_2 = 8'sd0;
        kernel_3 = 8'sd0; kernel_4 = 8'sd1; kernel_5 = 8'sd0;
        kernel_6 = 8'sd0; kernel_7 = 8'sd0; kernel_8 = 8'sd0;

        @(posedge clk); @(posedge clk);
        #1;

        check1({63'd0, out_valid}, {63'd0, 1'b0}, "Reset: out_valid=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: 4x3 image with identity kernel ===
        // Image (4 cols, 3 rows):
        // Row 0: 1  2  3  4
        // Row 1: 5  6  7  8
        // Row 2: 9  10 11 12
        // Identity kernel (k4=1): output = center pixel of 3x3 window
        // Valid outputs: (4-2)*(3-2) = 2 outputs
        // Window at (1,1): center=6; Window at (1,2): center=7

        img_width = 8'd4;
        kernel_0 = 8'sd0; kernel_1 = 8'sd0; kernel_2 = 8'sd0;
        kernel_3 = 8'sd0; kernel_4 = 8'sd1; kernel_5 = 8'sd0;
        kernel_6 = 8'sd0; kernel_7 = 8'sd0; kernel_8 = 8'sd0;

        // Row 0
        send_pixel(8'd1); check1({63'd0, out_valid}, {63'd0, 1'b0}, "R0C0: no output");
        send_pixel(8'd2); send_pixel(8'd3); send_pixel(8'd4);
        // Row 1
        send_pixel(8'd5); send_pixel(8'd6); send_pixel(8'd7); send_pixel(8'd8);
        // Row 2
        send_pixel(8'd9);
        check1({63'd0, out_valid}, {63'd0, 1'b0}, "R2C0: no output");
        send_pixel(8'd10);
        check1({63'd0, out_valid}, {63'd0, 1'b0}, "R2C1: no output");

        send_pixel(8'd11);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "R2C2: out_valid=1");
        check(pixel_out, 16'sd6, "R2C2: identity center=6");

        send_pixel(8'd12);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "R2C3: out_valid=1");
        check(pixel_out, 16'sd7, "R2C3: identity center=7");

        idle_cycle;
        check1({63'd0, out_valid}, {63'd0, 1'b0}, "After row2: out_valid=0");

        // === Test 2: 4x4 image with all-ones kernel (box filter) ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd4;
        kernel_0 = 8'sd1; kernel_1 = 8'sd1; kernel_2 = 8'sd1;
        kernel_3 = 8'sd1; kernel_4 = 8'sd1; kernel_5 = 8'sd1;
        kernel_6 = 8'sd1; kernel_7 = 8'sd1; kernel_8 = 8'sd1;

        // 4x4 uniform image: all pixels = 3
        // Each output = 9*3 = 27; 4 valid outputs
        send_pixel(8'd3); send_pixel(8'd3); send_pixel(8'd3); send_pixel(8'd3);
        send_pixel(8'd3); send_pixel(8'd3); send_pixel(8'd3); send_pixel(8'd3);
        // Row 2
        send_pixel(8'd3); send_pixel(8'd3);
        send_pixel(8'd3);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Box R2C2: valid");
        check(pixel_out, 16'sd27, "Box R2C2: sum=27");
        send_pixel(8'd3);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Box R2C3: valid");
        check(pixel_out, 16'sd27, "Box R2C3: sum=27");
        // Row 3
        send_pixel(8'd3); send_pixel(8'd3);
        send_pixel(8'd3);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Box R3C2: valid");
        check(pixel_out, 16'sd27, "Box R3C2: sum=27");
        send_pixel(8'd3);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Box R3C3: valid");
        check(pixel_out, 16'sd27, "Box R3C3: sum=27");

        idle_cycle;

        // === Test 3: Laplacian on uniform image ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd4;
        kernel_0 = 8'sd0;  kernel_1 = -8'sd1; kernel_2 = 8'sd0;
        kernel_3 = -8'sd1; kernel_4 = 8'sd4;  kernel_5 = -8'sd1;
        kernel_6 = 8'sd0;  kernel_7 = -8'sd1; kernel_8 = 8'sd0;

        // 4x3 uniform: all 10. Laplacian output = 0 for uniform.
        send_pixel(8'd10); send_pixel(8'd10); send_pixel(8'd10); send_pixel(8'd10);
        send_pixel(8'd10); send_pixel(8'd10); send_pixel(8'd10); send_pixel(8'd10);
        send_pixel(8'd10); send_pixel(8'd10);
        send_pixel(8'd10);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Lap R2C2: valid");
        check(pixel_out, 16'sd0, "Lap uniform: 0");
        send_pixel(8'd10);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Lap R2C3: valid");
        check(pixel_out, 16'sd0, "Lap uniform 2: 0");

        idle_cycle;

        // === Test 4: Negative kernel (all -1) on 3x3 image ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd3;
        kernel_0 = -8'sd1; kernel_1 = -8'sd1; kernel_2 = -8'sd1;
        kernel_3 = -8'sd1; kernel_4 = -8'sd1; kernel_5 = -8'sd1;
        kernel_6 = -8'sd1; kernel_7 = -8'sd1; kernel_8 = -8'sd1;

        // 3x3 image: all 5. One valid output = -9*5 = -45
        send_pixel(8'd5); send_pixel(8'd5); send_pixel(8'd5);
        send_pixel(8'd5); send_pixel(8'd5); send_pixel(8'd5);
        send_pixel(8'd5); send_pixel(8'd5);
        send_pixel(8'd5);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Neg: out_valid=1");
        check(pixel_out, -16'sd45, "Neg: -9*5 = -45");

        idle_cycle;

        // === Test 5: Varying image with box filter ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd4;
        kernel_0 = 8'sd1; kernel_1 = 8'sd1; kernel_2 = 8'sd1;
        kernel_3 = 8'sd1; kernel_4 = 8'sd1; kernel_5 = 8'sd1;
        kernel_6 = 8'sd1; kernel_7 = 8'sd1; kernel_8 = 8'sd1;

        // 4x3 image: 1 2 3 4 / 5 6 7 8 / 9 10 11 12
        // Window(1,1): 1+2+3+5+6+7+9+10+11 = 54
        // Window(1,2): 2+3+4+6+7+8+10+11+12 = 63
        send_pixel(8'd1); send_pixel(8'd2); send_pixel(8'd3); send_pixel(8'd4);
        send_pixel(8'd5); send_pixel(8'd6); send_pixel(8'd7); send_pixel(8'd8);
        send_pixel(8'd9); send_pixel(8'd10);

        send_pixel(8'd11);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Vary R2C2: valid");
        check(pixel_out, 16'sd54, "Vary box: sum=54");

        send_pixel(8'd12);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Vary R2C3: valid");
        check(pixel_out, 16'sd63, "Vary box: sum=63");

        idle_cycle;

        // === Test 6: Pause mid-stream ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd3;
        kernel_0 = 8'sd0; kernel_1 = 8'sd0; kernel_2 = 8'sd0;
        kernel_3 = 8'sd0; kernel_4 = 8'sd1; kernel_5 = 8'sd0;
        kernel_6 = 8'sd0; kernel_7 = 8'sd0; kernel_8 = 8'sd0;

        // 3x3 image: 1 2 3 / 4 5 6 / 7 8 9. Identity => output=5
        send_pixel(8'd1); send_pixel(8'd2); send_pixel(8'd3);
        send_pixel(8'd4);

        // Pause for 2 cycles
        idle_cycle;
        check1({63'd0, out_valid}, {63'd0, 1'b0}, "Pause: no output");
        idle_cycle;

        send_pixel(8'd5); send_pixel(8'd6);
        send_pixel(8'd7); send_pixel(8'd8);

        send_pixel(8'd9);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Pause: out_valid=1");
        check(pixel_out, 16'sd5, "Pause: identity center=5");

        idle_cycle;

        // === Test 7: Larger values ===
        rst = 1;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        img_width = 8'd3;
        kernel_0 = 8'sd2; kernel_1 = 8'sd0; kernel_2 = -8'sd2;
        kernel_3 = 8'sd2; kernel_4 = 8'sd0; kernel_5 = -8'sd2;
        kernel_6 = 8'sd2; kernel_7 = 8'sd0; kernel_8 = -8'sd2;

        // 3x3 image: all 100
        // Output = 2*100 + 0*100 + (-2)*100 + 2*100 + 0*100 + (-2)*100 + 2*100 + 0*100 + (-2)*100
        //        = 3*(200 - 200) = 0
        send_pixel(8'd100); send_pixel(8'd100); send_pixel(8'd100);
        send_pixel(8'd100); send_pixel(8'd100); send_pixel(8'd100);
        send_pixel(8'd100); send_pixel(8'd100);
        send_pixel(8'd100);
        check1({63'd0, out_valid}, {63'd0, 1'b1}, "Larger: valid");
        check(pixel_out, 16'sd0, "Larger: symmetric kernel on uniform = 0");

        idle_cycle;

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
