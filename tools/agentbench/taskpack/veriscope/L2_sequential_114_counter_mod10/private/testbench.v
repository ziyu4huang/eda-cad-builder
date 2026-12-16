module tb_counter_mod10;
    reg clk, rst;
    wire [3:0] count;
    counter_mod10 uut(.clk(clk), .rst(rst), .count(count));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass, fail, i;
    initial begin
        pass = 0; fail = 0;
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        for (i = 0; i < 20; i = i + 1) begin
            @(posedge clk); #1;
            if (count !== ((i + 1) % 10)) fail = fail + 1;
        end
        pass = (fail == 0) ? 20 : 0;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
