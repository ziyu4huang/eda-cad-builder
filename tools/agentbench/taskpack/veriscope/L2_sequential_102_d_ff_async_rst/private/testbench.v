module tb_d_ff_async_rst;
    reg clk, rst_n, d;
    wire q;
    d_ff_async_rst uut(.clk(clk), .rst_n(rst_n), .d(d), .q(q));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst_n = 0; d = 1; #7; if (q === 0) pass++; else fail++;
        rst_n = 1; #10; if (q === 1) pass++; else fail++;
        d = 0; #10; if (q === 0) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
