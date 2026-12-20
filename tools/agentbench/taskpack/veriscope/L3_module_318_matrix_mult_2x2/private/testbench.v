`timescale 1ns/1ps

module tb_matrix_mult_2x2;

    reg clk;
    reg rst;
    reg start;
    reg signed [7:0] a00, a01, a10, a11;
    reg signed [7:0] b00, b01, b10, b11;
    wire signed [15:0] c00, c01, c10, c11;
    wire done;

    matrix_mult_2x2 uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .a00(a00), .a01(a01), .a10(a10), .a11(a11),
        .b00(b00), .b01(b01), .b10(b10), .b11(b11),
        .c00(c00), .c01(c01), .c10(c10), .c11(c11),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer wait_count;

    task check_matrix;
        input signed [15:0] exp_c00, exp_c01, exp_c10, exp_c11;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (c00 === exp_c00 && c01 === exp_c01 && c10 === exp_c10 && c11 === exp_c11 && done === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  c00=%0d (exp %0d), c01=%0d (exp %0d)", c00, exp_c00, c01, exp_c01);
                $display("  c10=%0d (exp %0d), c11=%0d (exp %0d), done=%b", c10, exp_c10, c11, exp_c11, done);
            end
        end
    endtask

    task run_mult;
        input signed [7:0] ia00, ia01, ia10, ia11;
        input signed [7:0] ib00, ib01, ib10, ib11;
        begin
            @(posedge clk);
            #1;
            a00 = ia00; a01 = ia01; a10 = ia10; a11 = ia11;
            b00 = ib00; b01 = ib01; b10 = ib10; b11 = ib11;
            start = 1;
            @(posedge clk);
            #1;
            start = 0;
            // Wait for done
            wait_count = 0;
            while (!done && wait_count < 10) begin
                @(posedge clk);
                #1;
                wait_count = wait_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 2x2 Matrix Multiplier...");

        // Initialize
        rst = 1; start = 0;
        a00 = 0; a01 = 0; a10 = 0; a11 = 0;
        b00 = 0; b01 = 0; b10 = 0; b11 = 0;
        @(posedge clk); @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;

        // Test 1: Identity * Identity = Identity
        // [[1,0],[0,1]] * [[1,0],[0,1]] = [[1,0],[0,1]]
        run_mult(8'sd1, 8'sd0, 8'sd0, 8'sd1,
                 8'sd1, 8'sd0, 8'sd0, 8'sd1);
        check_matrix(16'sd1, 16'sd0, 16'sd0, 16'sd1, "I * I = I");

        // Test 2: done deasserts
        @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: done should deassert after one cycle", test_num);
        end

        // Test 3: [[2,3],[4,5]] * [[1,0],[0,1]] = [[2,3],[4,5]]
        run_mult(8'sd2, 8'sd3, 8'sd4, 8'sd5,
                 8'sd1, 8'sd0, 8'sd0, 8'sd1);
        check_matrix(16'sd2, 16'sd3, 16'sd4, 16'sd5, "A * I = A");

        // Test 4: [[1,2],[3,4]] * [[5,6],[7,8]]
        // c00 = 1*5+2*7=5+14=19, c01 = 1*6+2*8=6+16=22
        // c10 = 3*5+4*7=15+28=43, c11 = 3*6+4*8=18+32=50
        run_mult(8'sd1, 8'sd2, 8'sd3, 8'sd4,
                 8'sd5, 8'sd6, 8'sd7, 8'sd8);
        check_matrix(16'sd19, 16'sd22, 16'sd43, 16'sd50, "[[1,2],[3,4]]*[[5,6],[7,8]]");

        // Test 5: Zero matrix
        run_mult(8'sd0, 8'sd0, 8'sd0, 8'sd0,
                 8'sd5, 8'sd6, 8'sd7, 8'sd8);
        check_matrix(16'sd0, 16'sd0, 16'sd0, 16'sd0, "Zero * B = Zero");

        // Test 6: Negative values
        // [[-1,2],[3,-4]] * [[5,-6],[-7,8]]
        // c00 = -1*5+2*(-7)=-5-14=-19, c01 = -1*(-6)+2*8=6+16=22
        // c10 = 3*5+(-4)*(-7)=15+28=43, c11 = 3*(-6)+(-4)*8=-18-32=-50
        run_mult(-8'sd1, 8'sd2, 8'sd3, -8'sd4,
                 8'sd5, -8'sd6, -8'sd7, 8'sd8);
        check_matrix(-16'sd19, 16'sd22, 16'sd43, -16'sd50, "Negative values");

        // Test 7: All negative
        // [[-2,-3],[-4,-5]] * [[-1,-2],[-3,-4]]
        // c00 = (-2)*(-1)+(-3)*(-3)=2+9=11, c01 = (-2)*(-2)+(-3)*(-4)=4+12=16
        // c10 = (-4)*(-1)+(-5)*(-3)=4+15=19, c11 = (-4)*(-2)+(-5)*(-4)=8+20=28
        run_mult(-8'sd2, -8'sd3, -8'sd4, -8'sd5,
                 -8'sd1, -8'sd2, -8'sd3, -8'sd4);
        check_matrix(16'sd11, 16'sd16, 16'sd19, 16'sd28, "All negative");

        // Test 8: Large positive values
        // [[127,127],[127,127]] * [[1,1],[1,1]]
        // c00 = 127+127=254, c01 = 127+127=254
        // c10 = 127+127=254, c11 = 127+127=254
        run_mult(8'sd127, 8'sd127, 8'sd127, 8'sd127,
                 8'sd1, 8'sd1, 8'sd1, 8'sd1);
        check_matrix(16'sd254, 16'sd254, 16'sd254, 16'sd254, "Large positive");

        // Test 9: Max positive * max positive
        // [[127,0],[0,127]] * [[127,0],[0,127]] = [[16129,0],[0,16129]]
        run_mult(8'sd127, 8'sd0, 8'sd0, 8'sd127,
                 8'sd127, 8'sd0, 8'sd0, 8'sd127);
        check_matrix(16'sd16129, 16'sd0, 16'sd0, 16'sd16129, "Max diag * Max diag");

        // Test 10: -128 * -128 = 16384
        run_mult(8'sh80, 8'sd0, 8'sd0, 8'sh80,
                 8'sh80, 8'sd0, 8'sd0, 8'sh80);
        check_matrix(16'sd16384, 16'sd0, 16'sd0, 16'sd16384, "-128 diag squared");

        // Test 11: [[10,20],[30,40]] * [[2,0],[0,3]]
        // c00 = 10*2+20*0=20, c01 = 10*0+20*3=60
        // c10 = 30*2+40*0=60, c11 = 30*0+40*3=120
        run_mult(8'sd10, 8'sd20, 8'sd30, 8'sd40,
                 8'sd2, 8'sd0, 8'sd0, 8'sd3);
        check_matrix(16'sd20, 16'sd60, 16'sd60, 16'sd120, "Scaling matrix");

        // Test 12: Reset during computation
        @(posedge clk);
        #1;
        a00 = 8'sd5; a01 = 8'sd5; a10 = 8'sd5; a11 = 8'sd5;
        b00 = 8'sd5; b01 = 8'sd5; b10 = 8'sd5; b11 = 8'sd5;
        start = 1;
        @(posedge clk);
        #1;
        start = 0;
        @(posedge clk);
        #1;
        rst = 1;
        @(posedge clk);
        #1;
        rst = 0;
        @(posedge clk);
        #1;
        test_num = test_num + 1;
        if (done === 1'b0 && c00 === 16'sd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset should clear state", test_num);
        end

        // Test 13: Computation after reset
        run_mult(8'sd3, 8'sd4, 8'sd5, 8'sd6,
                 8'sd7, 8'sd8, 8'sd9, 8'sd10);
        // c00=3*7+4*9=21+36=57, c01=3*8+4*10=24+40=64
        // c10=5*7+6*9=35+54=89, c11=5*8+6*10=40+60=100
        check_matrix(16'sd57, 16'sd64, 16'sd89, 16'sd100, "Post-reset computation");

        // Test 14: [[1,-1],[-1,1]] * [[1,1],[1,1]]
        // c00=1-1=0, c01=1-1=0, c10=-1+1=0, c11=-1+1=0
        run_mult(8'sd1, -8'sd1, -8'sd1, 8'sd1,
                 8'sd1, 8'sd1, 8'sd1, 8'sd1);
        check_matrix(16'sd0, 16'sd0, 16'sd0, 16'sd0, "Difference pattern");

        // Test 15: Back-to-back operations
        run_mult(8'sd2, 8'sd0, 8'sd0, 8'sd2,
                 8'sd3, 8'sd0, 8'sd0, 8'sd3);
        check_matrix(16'sd6, 16'sd0, 16'sd0, 16'sd6, "Back-to-back #1: 2I*3I=6I");

        run_mult(8'sd10, 8'sd0, 8'sd0, 8'sd10,
                 8'sd10, 8'sd0, 8'sd0, 8'sd10);
        check_matrix(16'sd100, 16'sd0, 16'sd0, 16'sd100, "Back-to-back #2: 10I*10I=100I");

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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
