`timescale 1ns/1ps

module tb_dct_1d_8pt;

    reg clk, rst, start;
    reg signed [7:0] x0, x1, x2, x3, x4, x5, x6, x7;
    wire signed [15:0] y0, y1, y2, y3, y4, y5, y6, y7;
    wire done;

    dct_1d_8pt uut (
        .clk(clk), .rst(rst), .start(start),
        .x0(x0), .x1(x1), .x2(x2), .x3(x3),
        .x4(x4), .x5(x5), .x6(x6), .x7(x7),
        .y0(y0), .y1(y1), .y2(y2), .y3(y3),
        .y4(y4), .y5(y5), .y6(y6), .y7(y7),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Reference computation using same coefficient table
    // Coefficients C[k][n] stored flat
    integer C [0:63];
    integer ref_y [0:7];
    integer xin [0:7];
    integer ki, ni, acc_val;

    initial begin
        // k=0
        C[0]=256; C[1]=256; C[2]=256; C[3]=256; C[4]=256; C[5]=256; C[6]=256; C[7]=256;
        // k=1
        C[8]=251; C[9]=213; C[10]=142; C[11]=50; C[12]=-50; C[13]=-142; C[14]=-213; C[15]=-251;
        // k=2
        C[16]=237; C[17]=98; C[18]=-98; C[19]=-237; C[20]=-237; C[21]=-98; C[22]=98; C[23]=237;
        // k=3
        C[24]=213; C[25]=-50; C[26]=-251; C[27]=-142; C[28]=142; C[29]=251; C[30]=50; C[31]=-213;
        // k=4
        C[32]=181; C[33]=-181; C[34]=-181; C[35]=181; C[36]=181; C[37]=-181; C[38]=-181; C[39]=181;
        // k=5
        C[40]=142; C[41]=-251; C[42]=50; C[43]=213; C[44]=-213; C[45]=-50; C[46]=251; C[47]=-142;
        // k=6
        C[48]=98; C[49]=-237; C[50]=237; C[51]=-98; C[52]=-98; C[53]=237; C[54]=-237; C[55]=98;
        // k=7
        C[56]=50; C[57]=-142; C[58]=213; C[59]=-251; C[60]=251; C[61]=-213; C[62]=142; C[63]=-50;
    end

    task compute_ref;
        begin
            for (ki = 0; ki < 8; ki = ki + 1) begin
                acc_val = 0;
                for (ni = 0; ni < 8; ni = ni + 1) begin
                    acc_val = acc_val + xin[ni] * C[ki*8 + ni];
                end
                // Truncate to 16-bit signed (same as hardware)
                ref_y[ki] = acc_val;
            end
        end
    endtask

    task check_dct;
        input [255:0] desc;
        reg ok;
        begin
            test_num = test_num + 1;
            compute_ref;
            ok = 1;
            if (y0 !== ref_y[0][15:0]) ok = 0;
            if (y1 !== ref_y[1][15:0]) ok = 0;
            if (y2 !== ref_y[2][15:0]) ok = 0;
            if (y3 !== ref_y[3][15:0]) ok = 0;
            if (y4 !== ref_y[4][15:0]) ok = 0;
            if (y5 !== ref_y[5][15:0]) ok = 0;
            if (y6 !== ref_y[6][15:0]) ok = 0;
            if (y7 !== ref_y[7][15:0]) ok = 0;
            if (done !== 1'b1) ok = 0;
            if (ok) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  y0=%0d(exp %0d) y1=%0d(exp %0d) y2=%0d(exp %0d) y3=%0d(exp %0d)",
                         y0, ref_y[0][15:0], y1, ref_y[1][15:0], y2, ref_y[2][15:0], y3, ref_y[3][15:0]);
                $display("  y4=%0d(exp %0d) y5=%0d(exp %0d) y6=%0d(exp %0d) y7=%0d(exp %0d)",
                         y4, ref_y[4][15:0], y5, ref_y[5][15:0], y6, ref_y[6][15:0], y7, ref_y[7][15:0]);
                $display("  done=%b", done);
            end
        end
    endtask

    initial begin
        $display("Testing 1D 8-Point DCT...");

        rst = 1; start = 0;
        x0 = 0; x1 = 0; x2 = 0; x3 = 0;
        x4 = 0; x5 = 0; x6 = 0; x7 = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: All zeros
        xin[0]=0; xin[1]=0; xin[2]=0; xin[3]=0;
        xin[4]=0; xin[5]=0; xin[6]=0; xin[7]=0;
        x0=0; x1=0; x2=0; x3=0; x4=0; x5=0; x6=0; x7=0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("All zeros");

        // Test 2: done should deassert
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (done === 1'b0) pass_count = pass_count + 1;
        else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert", test_num);
        end

        // Test 3: Impulse at x0=1
        xin[0]=1; xin[1]=0; xin[2]=0; xin[3]=0;
        xin[4]=0; xin[5]=0; xin[6]=0; xin[7]=0;
        x0=1; x1=0; x2=0; x3=0; x4=0; x5=0; x6=0; x7=0;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Impulse x0=1");

        // Test 4: All ones (DC)
        xin[0]=1; xin[1]=1; xin[2]=1; xin[3]=1;
        xin[4]=1; xin[5]=1; xin[6]=1; xin[7]=1;
        x0=1; x1=1; x2=1; x3=1; x4=1; x5=1; x6=1; x7=1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("All ones DC");

        // Test 5: Ramp 0,1,2,...,7
        xin[0]=0; xin[1]=1; xin[2]=2; xin[3]=3;
        xin[4]=4; xin[5]=5; xin[6]=6; xin[7]=7;
        x0=0; x1=1; x2=2; x3=3; x4=4; x5=5; x6=6; x7=7;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Ramp 0-7");

        // Test 6: Negative values
        xin[0]=-1; xin[1]=-2; xin[2]=-3; xin[3]=-4;
        xin[4]=-5; xin[5]=-6; xin[6]=-7; xin[7]=-8;
        x0=-1; x1=-2; x2=-3; x3=-4; x4=-5; x5=-6; x6=-7; x7=-8;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Negative ramp");

        // Test 7: Alternating +1/-1
        xin[0]=1; xin[1]=-1; xin[2]=1; xin[3]=-1;
        xin[4]=1; xin[5]=-1; xin[6]=1; xin[7]=-1;
        x0=1; x1=-1; x2=1; x3=-1; x4=1; x5=-1; x6=1; x7=-1;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Alternating +-1");

        // Test 8: Large values
        xin[0]=127; xin[1]=-128; xin[2]=100; xin[3]=-50;
        xin[4]=64; xin[5]=-32; xin[6]=16; xin[7]=-8;
        x0=127; x1=-128; x2=100; x3=-50; x4=64; x5=-32; x6=16; x7=-8;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Mixed large values");

        // Test 9: Symmetric input
        xin[0]=10; xin[1]=20; xin[2]=30; xin[3]=40;
        xin[4]=40; xin[5]=30; xin[6]=20; xin[7]=10;
        x0=10; x1=20; x2=30; x3=40; x4=40; x5=30; x6=20; x7=10;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_dct("Symmetric input");

        // Test 10: Reset mid-computation
        x0=50; x1=50; x2=50; x3=50; x4=50; x5=50; x6=50; x7=50;
        start = 1;
        @(posedge clk); #1;
        start = 0;
        rst = 1;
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
