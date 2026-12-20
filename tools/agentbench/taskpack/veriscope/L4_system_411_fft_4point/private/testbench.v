`timescale 1ns/1ps

module tb_fft_4pt;

    reg clk, rst, start;
    reg signed [15:0] x0_re, x0_im, x1_re, x1_im;
    reg signed [15:0] x2_re, x2_im, x3_re, x3_im;
    wire signed [15:0] y0_re, y0_im, y1_re, y1_im;
    wire signed [15:0] y2_re, y2_im, y3_re, y3_im;
    wire done;

    fft_4pt uut (
        .clk(clk), .rst(rst), .start(start),
        .x0_re(x0_re), .x0_im(x0_im),
        .x1_re(x1_re), .x1_im(x1_im),
        .x2_re(x2_re), .x2_im(x2_im),
        .x3_re(x3_re), .x3_im(x3_im),
        .y0_re(y0_re), .y0_im(y0_im),
        .y1_re(y1_re), .y1_im(y1_im),
        .y2_re(y2_re), .y2_im(y2_im),
        .y3_re(y3_re), .y3_im(y3_im),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_fft;
        input signed [15:0] ey0r, ey0i, ey1r, ey1i, ey2r, ey2i, ey3r, ey3i;
        input exp_done;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (y0_re !== ey0r || y0_im !== ey0i ||
                y1_re !== ey1r || y1_im !== ey1i ||
                y2_re !== ey2r || y2_im !== ey2i ||
                y3_re !== ey3r || y3_im !== ey3i ||
                done !== exp_done) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  Y0=(%0d,%0d) exp(%0d,%0d)", y0_re, y0_im, ey0r, ey0i);
                $display("  Y1=(%0d,%0d) exp(%0d,%0d)", y1_re, y1_im, ey1r, ey1i);
                $display("  Y2=(%0d,%0d) exp(%0d,%0d)", y2_re, y2_im, ey2r, ey2i);
                $display("  Y3=(%0d,%0d) exp(%0d,%0d)", y3_re, y3_im, ey3r, ey3i);
                $display("  done=%b exp=%b", done, exp_done);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 4-Point FFT...");

        rst = 1; start = 0;
        x0_re = 0; x0_im = 0; x1_re = 0; x1_im = 0;
        x2_re = 0; x2_im = 0; x3_re = 0; x3_im = 0;

        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: All ones, real only: x = [1, 1, 1, 1]
        // FFT: Y[0]=4, Y[1]=0, Y[2]=0, Y[3]=0
        x0_re = 16'sd1; x0_im = 16'sd0;
        x1_re = 16'sd1; x1_im = 16'sd0;
        x2_re = 16'sd1; x2_im = 16'sd0;
        x3_re = 16'sd1; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd4, 16'sd0, 16'sd0, 16'sd0,
                  16'sd0, 16'sd0, 16'sd0, 16'sd0, 1'b1, "x=[1,1,1,1]");

        @(posedge clk); #1;
        // done should deassert
        test_num = test_num + 1;
        if (done === 1'b0) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert", test_num);
        end

        // Test 3: x = [1, 0, 0, 0] (impulse)
        // FFT: Y[0]=1, Y[1]=1-j0, Y[2]=1, Y[3]=1+j0
        // Actually: Y[0]=1+0j, Y[1]=1+0j, Y[2]=1+0j, Y[3]=1+0j
        // Wait: DFT of [1,0,0,0]:
        //  Y[0] = 1, Y[1] = 1, Y[2] = 1, Y[3] = 1
        x0_re = 16'sd1; x0_im = 16'sd0;
        x1_re = 16'sd0; x1_im = 16'sd0;
        x2_re = 16'sd0; x2_im = 16'sd0;
        x3_re = 16'sd0; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd1, 16'sd0, 16'sd1, 16'sd0,
                  16'sd1, 16'sd0, 16'sd1, 16'sd0, 1'b1, "x=[1,0,0,0] impulse");

        // Test 4: x = [1, -1, 1, -1]
        // DFT: Y[0]=0, Y[1]=0, Y[2]=4, Y[3]=0
        @(posedge clk); #1;
        x0_re = 16'sd1; x0_im = 16'sd0;
        x1_re = -16'sd1; x1_im = 16'sd0;
        x2_re = 16'sd1; x2_im = 16'sd0;
        x3_re = -16'sd1; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd0, 16'sd0, 16'sd0, 16'sd0,
                  16'sd4, 16'sd0, 16'sd0, 16'sd0, 1'b1, "x=[1,-1,1,-1]");

        // Test 5: x = [1, j, -1, -j] => x = [(1,0),(0,1),(-1,0),(0,-1)]
        // DFT: Y[0]=0, Y[1]=4, Y[2]=0, Y[3]=0
        @(posedge clk); #1;
        x0_re = 16'sd1;  x0_im = 16'sd0;
        x1_re = 16'sd0;  x1_im = 16'sd1;
        x2_re = -16'sd1; x2_im = 16'sd0;
        x3_re = 16'sd0;  x3_im = -16'sd1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd0, 16'sd0, 16'sd4, 16'sd0,
                  16'sd0, 16'sd0, 16'sd0, 16'sd0, 1'b1, "x=[1,j,-1,-j]");

        // Test 6: x = [1, 2, 3, 4]
        // DFT: Y[0]=10, Y[1]=-2+2j, Y[2]=-2, Y[3]=-2-2j
        @(posedge clk); #1;
        x0_re = 16'sd1; x0_im = 16'sd0;
        x1_re = 16'sd2; x1_im = 16'sd0;
        x2_re = 16'sd3; x2_im = 16'sd0;
        x3_re = 16'sd4; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd10, 16'sd0, -16'sd2, 16'sd2,
                  -16'sd2, 16'sd0, -16'sd2, -16'sd2, 1'b1, "x=[1,2,3,4]");

        // Test 7: x = [0, 0, 0, 0]
        @(posedge clk); #1;
        x0_re = 16'sd0; x0_im = 16'sd0;
        x1_re = 16'sd0; x1_im = 16'sd0;
        x2_re = 16'sd0; x2_im = 16'sd0;
        x3_re = 16'sd0; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd0, 16'sd0, 16'sd0, 16'sd0,
                  16'sd0, 16'sd0, 16'sd0, 16'sd0, 1'b1, "x=[0,0,0,0]");

        // Test 8: x = [100, -100, 100, -100]
        // DFT: Y[0]=0, Y[1]=0, Y[2]=400, Y[3]=0
        @(posedge clk); #1;
        x0_re = 16'sd100;  x0_im = 16'sd0;
        x1_re = -16'sd100; x1_im = 16'sd0;
        x2_re = 16'sd100;  x2_im = 16'sd0;
        x3_re = -16'sd100; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd0, 16'sd0, 16'sd0, 16'sd0,
                  16'sd400, 16'sd0, 16'sd0, 16'sd0, 1'b1, "x=[100,-100,100,-100]");

        // Test 9: Reset mid-computation
        @(posedge clk); #1;
        x0_re = 16'sd5; x0_im = 16'sd0;
        x1_re = 16'sd5; x1_im = 16'sd0;
        x2_re = 16'sd5; x2_im = 16'sd0;
        x3_re = 16'sd5; x3_im = 16'sd0;
        start = 1;
        @(posedge clk); #1;
        start = 0; rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (done === 1'b0) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset should clear done", test_num);
        end
        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 10: Complex input x = [(1,1),(2,2),(3,3),(4,4)]
        // DFT: Y[k] = sum x[n]*W^(nk)
        // Y[0] = (10,10)
        // Y[1] = (-2+2j) applied to both real/imag: re=(-2 + 2)=  re: (1-3) + (4-2) = 0... let me compute:
        // Let me compute properly:
        // x0=(1,1), x1=(2,2), x2=(3,3), x3=(4,4)
        // Stage 1 (bit-reverse: x0,x2,x1,x3):
        //   t0 = x0+x2 = (4,4), t1 = x0-x2 = (-2,-2)
        //   t2 = x1+x3 = (6,6), t3 = x1-x3 = (-2,-2)
        // Stage 2:
        //   Y0 = t0+t2 = (10,10)
        //   W4^1*t3 = -j*(-2-2j) = (-2j + 2) = (re=-2, im=-2) => -j*(a+jb) = (b,-a) = (-2, 2)
        //   Y1 = t1 + (t3_im, -t3_re) = (-2,-2) + (-2,2) = (-4,0)
        //   Y2 = t0-t2 = (-2,-2)
        //   Y3 = t1 - (t3_im, -t3_re) = (-2,-2) - (-2,2) = (0,-4)
        x0_re = 16'sd1; x0_im = 16'sd1;
        x1_re = 16'sd2; x1_im = 16'sd2;
        x2_re = 16'sd3; x2_im = 16'sd3;
        x3_re = 16'sd4; x3_im = 16'sd4;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        check_fft(16'sd10, 16'sd10, -16'sd4, 16'sd0,
                  -16'sd2, -16'sd2, 16'sd0, -16'sd4, 1'b1, "x=[(1,1),(2,2),(3,3),(4,4)]");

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
