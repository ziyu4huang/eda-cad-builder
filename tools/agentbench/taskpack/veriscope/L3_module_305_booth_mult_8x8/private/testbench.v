`timescale 1ns/1ps

module tb_booth_mult_8x8;

    reg  signed [7:0]  a, b;
    wire signed [15:0] product;

    booth_mult_8x8 uut (
        .a(a),
        .b(b),
        .product(product)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input signed [7:0]  t_a, t_b;
        input signed [15:0] exp_product;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            a = t_a;
            b = t_b;
            #10;
            if (product === exp_product) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - a=%0d b=%0d product=%0d(exp %0d)",
                         test_num, test_desc, t_a, t_b, product, exp_product);
            end
        end
    endtask

    initial begin
        $display("Testing 8x8 Booth Multiplier...");

        // Zero cases
        check(8'sd0, 8'sd0, 16'sd0, "0*0=0");
        check(8'sd1, 8'sd0, 16'sd0, "1*0=0");
        check(8'sd0, 8'sd1, 16'sd0, "0*1=0");
        check(-8'sd1, 8'sd0, 16'sd0, "-1*0=0");

        // Identity
        check(8'sd1, 8'sd1, 16'sd1, "1*1=1");
        check(8'sd1, -8'sd1, -16'sd1, "1*-1=-1");
        check(-8'sd1, 8'sd1, -16'sd1, "-1*1=-1");
        check(-8'sd1, -8'sd1, 16'sd1, "-1*-1=1");

        // Small positive * positive
        check(8'sd3, 8'sd4, 16'sd12, "3*4=12");
        check(8'sd7, 8'sd8, 16'sd56, "7*8=56");
        check(8'sd10, 8'sd10, 16'sd100, "10*10=100");
        check(8'sd15, 8'sd15, 16'sd225, "15*15=225");

        // Positive * negative
        check(8'sd5, -8'sd3, -16'sd15, "5*-3=-15");
        check(8'sd12, -8'sd7, -16'sd84, "12*-7=-84");
        check(8'sd100, -8'sd1, -16'sd100, "100*-1=-100");

        // Negative * positive
        check(-8'sd6, 8'sd9, -16'sd54, "-6*9=-54");
        check(-8'sd20, 8'sd5, -16'sd100, "-20*5=-100");

        // Negative * negative
        check(-8'sd4, -8'sd5, 16'sd20, "-4*-5=20");
        check(-8'sd10, -8'sd10, 16'sd100, "-10*-10=100");
        check(-8'sd7, -8'sd13, 16'sd91, "-7*-13=91");

        // Boundary values
        check(8'sd127, 8'sd1, 16'sd127, "127*1=127");
        check(8'sd127, 8'sd2, 16'sd254, "127*2=254");
        check(8'sd127, 8'sd127, 16'sd16129, "127*127=16129");
        check(-8'sd128, 8'sd1, -16'sd128, "-128*1=-128");
        check(-8'sd128, -8'sd1, 16'sd128, "-128*-1=128");
        check(8'sd127, -8'sd1, -16'sd127, "127*-1=-127");
        check(-8'sd128, 8'sd127, -16'sd16256, "-128*127=-16256");

        // Powers of 2
        check(8'sd2, 8'sd64, 16'sd128, "2*64=128");
        check(8'sd4, 8'sd32, 16'sd128, "4*32=128");
        check(8'sd16, 8'sd8, 16'sd128, "16*8=128");
        check(-8'sd2, 8'sd64, -16'sd128, "-2*64=-128");

        // Misc
        check(8'sd25, 8'sd4, 16'sd100, "25*4=100");
        check(-8'sd50, 8'sd2, -16'sd100, "-50*2=-100");
        check(8'sd33, 8'sd3, 16'sd99, "33*3=99");
        check(-8'sd11, -8'sd11, 16'sd121, "-11*-11=121");

        // Large magnitude
        check(-8'sd128, -8'sd128, 16'sd16384, "-128*-128=16384");
        check(8'sd100, 8'sd100, 16'sd10000, "100*100=10000");
        check(-8'sd100, 8'sd100, -16'sd10000, "-100*100=-10000");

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

endmodule
