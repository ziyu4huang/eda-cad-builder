module tb_fifo_8x8;
    reg clk, rst, wr_en, rd_en;
    reg [7:0] din;
    wire [7:0] dout;
    wire full, empty;
    fifo_8x8 uut(.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
                 .din(din), .dout(dout), .full(full), .empty(empty));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; wr_en = 0; rd_en = 0; din = 0; #20; rst = 0;
        wr_en = 1; din = 8'hAA; #10; din = 8'h55; #10;
        wr_en = 0; rd_en = 1; #10;
        if (dout === 8'hAA) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
