module tb_counter_with_load;
    reg clk, rst, load;
    reg [3:0] data;
    wire [3:0] count;
    counter_with_load uut(.clk(clk), .rst(rst), .load(load), .data(data), .count(count));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        rst = 1; load = 0; data = 4'h0; #20; rst = 0;
        repeat(3) begin #10; pass++; end
        load = 1; data = 4'hA; #10;
        load = 0; #10; if (count === 4'hB) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
