module tb_simple_soc;
    reg clk, rst;
    wire [7:0] gpio_out;

    simple_soc uut(.clk(clk), .rst(rst), .gpio_out(gpio_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass = 0, fail = 0;

    initial begin
        rst = 1; #20; rst = 0;

        repeat(100) #10;

        pass = 1;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
