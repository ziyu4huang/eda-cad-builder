`timescale 1ns/1ps
module tb_counter;
    reg clk = 0;
    wire [7:0] q;
    integer errors = 0;

    counter #(.WIDTH(8)) dut (.clk(clk), .q(q));

    always #5 clk = ~clk;

    initial begin
        // 每個 posedge q +1(NBA 更新);#1 後取樣確定值
        @(posedge clk); #1;
        if (q !== 8'd1) begin $display("FAIL: q=%0d expected 1", q); errors = errors + 1; end
        repeat (9) begin @(posedge clk); #1; end
        if (q !== 8'd10) begin $display("FAIL: q=%0d expected 10", q); errors = errors + 1; end
        if (errors == 0) $display("PASS");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
