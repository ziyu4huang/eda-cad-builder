// mcy regression 測試台:reset 後跑 10 週期,檢查 count == 10
`timescale 1ns/1ps

module counter_tb;

    reg clk = 0;
    reg rst = 1;
    wire [7:0] count;

    counter dut(.clk(clk), .rst(rst), .count(count));

    always #5 clk = ~clk;

    integer i;
    initial begin
        repeat (2) @(posedge clk);
        rst <= 0;
        repeat (10) @(posedge clk);
        if (count == 8'd10)
            $display("PASS");
        else begin
            $display("ERROR: count=%0d expected 10", count);
            $display("ERROR");
        end
        $finish;
    end

endmodule
