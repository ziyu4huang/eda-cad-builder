`timescale 1ns/1ps
module tb;
    reg clk, rst;
    reg [1:0] coin;
    wire dispense, change;
    vending_machine dut(.clk(clk), .rst(rst), .coin(coin), .dispense(dispense), .change(change));
    initial clk = 0;
    always #5 clk = ~clk;
    integer fail;
    initial begin
        fail = 0; rst = 1; coin = 0;
        @(posedge clk); #1; @(posedge clk); #1; rst = 0;
        // Insert 5+5+5 = 15
        coin = 2'b01; @(posedge clk); #1; coin = 2'b01; @(posedge clk); #1;
        coin = 2'b01; @(posedge clk); #1;
        if (!dispense) fail = fail + 1;
        if (change) fail = fail + 1;
        coin = 0; @(posedge clk); #1;
        // Insert 10+10 = 20, should dispense + change
        coin = 2'b10; @(posedge clk); #1; coin = 2'b10; @(posedge clk); #1;
        if (!dispense) fail = fail + 1;
        if (!change) fail = fail + 1;
        coin = 0; @(posedge clk); #1;
        if (fail == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail);
        $finish;
    end
endmodule
