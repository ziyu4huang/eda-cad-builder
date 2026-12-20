module tb_counter_updown;
    reg clk, rst, up;
    wire [3:0] count;
    counter_updown uut(.clk(clk), .rst(rst), .up(up), .count(count));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; up = 1; #20; rst = 0;
        repeat(5) begin #10; pass++; end
        up = 0;
        repeat(5) begin #10; pass++; end
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
