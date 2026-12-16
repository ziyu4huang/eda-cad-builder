module tb_t_flip_flop;
    reg clk, rst, t;
    wire q;
    t_flip_flop uut(.clk(clk), .rst(rst), .t(t), .q(q));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; t = 0; #20; rst = 0;
        t = 1; #10; if (q === 1) pass++; else fail++;
        #10; if (q === 0) pass++; else fail++;
        t = 0; #10; if (q === 0) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
