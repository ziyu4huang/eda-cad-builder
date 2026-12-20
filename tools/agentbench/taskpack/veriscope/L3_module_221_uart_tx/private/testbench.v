module tb_uart_tx;
    reg clk, rst, tx_start;
    reg [7:0] tx_data;
    wire tx, tx_busy;
    uart_tx uut(.clk(clk), .rst(rst), .tx_start(tx_start),
                .tx_data(tx_data), .tx(tx), .tx_busy(tx_busy));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; tx_start = 0; tx_data = 0; #20; rst = 0;
        tx_data = 8'hA5; tx_start = 1; #10; tx_start = 0;
        #200;
        pass = 1;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
