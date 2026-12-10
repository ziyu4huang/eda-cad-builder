`timescale 1ns/1ps
module tb_counter;
    reg clk = 0;
    wire [7:0] q;
    integer errors = 0;

    counter #(.WIDTH(8)) dut (.clk(clk), .q(q));

    always #5 clk = ~clk;

    initial begin
        // q 每個 posedge +1;跑 10 cycles
        @(posedge clk); @(posedge clk);
        if (q !== 8'd2) begin $display("FAIL: q=%0d expected 2", q); errors = errors + 1; end
        repeat (8) @(posedge clk);
        if (q !== 8'd10) begin $display("FAIL: q=%0d expected 10", q); errors = errors + 1; end
        if (errors == 0) $display("PASS");
        else $display("FAIL: %0d errors", errors);
        $finish;
    end
endmodule
