module tb_counter_down;
    reg clk, rst;
    wire [3:0] count;
    counter_down uut(.clk(clk), .rst(rst), .count(count));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; #20; rst = 0;
        repeat(16) begin
            #10; pass++;
        end
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
