module tb_jk_flip_flop;
    reg clk, rst, j, k;
    wire q;
    jk_flip_flop uut(.clk(clk), .rst(rst), .j(j), .k(k), .q(q));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; j = 0; k = 0; #20; rst = 0;
        j = 1; k = 0; #10; if (q === 1) pass++; else fail++;
        j = 0; k = 1; #10; if (q === 0) pass++; else fail++;
        j = 1; k = 1; #10; if (q === 1) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
