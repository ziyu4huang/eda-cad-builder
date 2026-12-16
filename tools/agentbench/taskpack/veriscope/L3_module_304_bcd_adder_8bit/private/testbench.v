`timescale 1ns/1ps

module tb_bcd_adder_8bit;

    reg  [7:0] a, b;
    reg        cin;
    wire [7:0] sum;
    wire       cout;

    bcd_adder_8bit uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] t_a, t_b;
        input       t_cin;
        input [7:0] exp_sum;
        input       exp_cout;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            a = t_a;
            b = t_b;
            cin = t_cin;
            #10;
            if (sum === exp_sum && cout === exp_cout) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - a=%h b=%h cin=%b sum=%h(exp %h) cout=%b(exp %b)",
                         test_num, test_desc, t_a, t_b, t_cin, sum, exp_sum, cout, exp_cout);
            end
        end
    endtask

    initial begin
        $display("Testing 8-Bit BCD Adder...");

        // Basic additions without carry-in
        check(8'h00, 8'h00, 1'b0, 8'h00, 1'b0, "0+0=0");
        check(8'h01, 8'h02, 1'b0, 8'h03, 1'b0, "1+2=3");
        check(8'h05, 8'h04, 1'b0, 8'h09, 1'b0, "5+4=9");
        check(8'h09, 8'h01, 1'b0, 8'h10, 1'b0, "9+1=10");
        check(8'h15, 8'h27, 1'b0, 8'h42, 1'b0, "15+27=42");
        check(8'h49, 8'h51, 1'b0, 8'h00, 1'b1, "49+51=100");
        check(8'h99, 8'h01, 1'b0, 8'h00, 1'b1, "99+1=100");
        check(8'h99, 8'h99, 1'b0, 8'h98, 1'b1, "99+99=198");
        check(8'h50, 8'h50, 1'b0, 8'h00, 1'b1, "50+50=100");
        check(8'h36, 8'h47, 1'b0, 8'h83, 1'b0, "36+47=83");

        // With carry-in
        check(8'h00, 8'h00, 1'b1, 8'h01, 1'b0, "0+0+1=1");
        check(8'h09, 8'h00, 1'b1, 8'h10, 1'b0, "9+0+1=10");
        check(8'h99, 8'h00, 1'b1, 8'h00, 1'b1, "99+0+1=100");
        check(8'h99, 8'h99, 1'b1, 8'h99, 1'b1, "99+99+1=199");
        check(8'h45, 8'h54, 1'b1, 8'h00, 1'b1, "45+54+1=100");

        // Lower digit carry cases
        check(8'h08, 8'h07, 1'b0, 8'h15, 1'b0, "8+7=15");
        check(8'h06, 8'h06, 1'b0, 8'h12, 1'b0, "6+6=12");
        check(8'h19, 8'h19, 1'b0, 8'h38, 1'b0, "19+19=38");
        check(8'h29, 8'h39, 1'b0, 8'h68, 1'b0, "29+39=68");

        // Upper digit carry cases
        check(8'h80, 8'h30, 1'b0, 8'h10, 1'b1, "80+30=110");
        check(8'h70, 8'h40, 1'b0, 8'h10, 1'b1, "70+40=110");
        check(8'h90, 8'h90, 1'b0, 8'h80, 1'b1, "90+90=180");

        // Both digit carry
        check(8'h55, 8'h55, 1'b0, 8'h10, 1'b1, "55+55=110");
        check(8'h67, 8'h88, 1'b0, 8'h55, 1'b1, "67+88=155");
        check(8'h78, 8'h56, 1'b0, 8'h34, 1'b1, "78+56=134");
        check(8'h89, 8'h78, 1'b0, 8'h67, 1'b1, "89+78=167");

        // Edge cases
        check(8'h00, 8'h99, 1'b0, 8'h99, 1'b0, "0+99=99");
        check(8'h10, 8'h90, 1'b0, 8'h00, 1'b1, "10+90=100");
        check(8'h01, 8'h99, 1'b0, 8'h00, 1'b1, "1+99=100");
        check(8'h11, 8'h11, 1'b0, 8'h22, 1'b0, "11+11=22");
        check(8'h44, 8'h44, 1'b0, 8'h88, 1'b0, "44+44=88");
        check(8'h05, 8'h05, 1'b1, 8'h11, 1'b0, "5+5+1=11");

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
