module tb_d_flip_flop;
    reg clk, rst, d;
    wire q;
    d_flip_flop uut(.clk(clk), .rst(rst), .d(d), .q(q));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; d = 0; #20; rst = 0;
        d = 0; #10; if (q === 0) pass++; else fail++;
        d = 1; #10; if (q === 1) pass++; else fail++;
        d = 0; #10; if (q === 0) pass++; else fail++;
        rst = 1; d = 1; #10; if (q === 0) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
