module tb_counter_4bit;
    reg clk, rst;
    wire [3:0] count;
    counter_4bit uut(.clk(clk), .rst(rst), .count(count));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass, fail, i;
    initial begin
        pass = 0; fail = 0;
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        for (i = 1; i <= 16; i = i + 1) begin
            @(posedge clk); #1;
            if (count !== i[3:0]) fail = fail + 1;
        end
        pass = (fail == 0) ? 16 : 0;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
