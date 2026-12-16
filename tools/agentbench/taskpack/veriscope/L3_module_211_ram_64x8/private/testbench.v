module tb_ram_64x8;
    reg clk, we;
    reg [5:0] addr;
    reg [7:0] din;
    wire [7:0] dout;
    ram_64x8 uut(.clk(clk), .we(we), .addr(addr), .din(din), .dout(dout));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        we = 1; addr = 6'd0; din = 8'hAA; #10;
        addr = 6'd1; din = 8'h55; #10;
        we = 0; addr = 6'd0; #10; #1;
        if (dout === 8'hAA) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
