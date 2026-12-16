module tb_shift_reg_siso;
    reg clk, rst, si;
    wire so;

    shift_reg_siso uut(.clk(clk), .rst(rst), .si(si), .so(so));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        rst = 1; si = 0; #20; rst = 0;

        // Shift in 1010
        si = 1; #10; si = 0; #10; si = 1; #10; si = 0; #10;

        // Check output
        if (so === 1) pass_count++; else fail_count++;
        #10; if (so === 0) pass_count++; else fail_count++;
        #10; if (so === 1) pass_count++; else fail_count++;
        #10; if (so === 0) pass_count++; else fail_count++;

        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $finish;
    end
endmodule
