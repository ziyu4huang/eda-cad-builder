module tb_register_8bit;
    reg clk, rst;
    reg [7:0] d;
    wire [7:0] q;
    register_8bit uut(.clk(clk), .rst(rst), .d(d), .q(q));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; d = 8'h00; #20; rst = 0;
        d = 8'hAA; #10; if (q === 8'hAA) pass++; else fail++;
        d = 8'h55; #10; if (q === 8'h55) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
