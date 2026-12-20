`timescale 1ns/1ps
module tb;
    reg clk, rst, in;
    wire detected;
    seq_det_1101 dut(.clk(clk), .rst(rst), .in(in), .detected(detected));
    initial clk = 0;
    always #5 clk = ~clk;
    integer fail;
    task send_bit; input b; begin in = b; @(posedge clk); #1; end endtask
    initial begin
        fail = 0; rst = 1; in = 0;
        @(posedge clk); #1; @(posedge clk); #1; rst = 0;
        // Send 1101 pattern
        send_bit(1); send_bit(1); send_bit(0); send_bit(1);
        if (!detected) fail = fail + 1;
        // Continue - overlapping: 1101 1 -> could start new
        send_bit(0); // not detected here
        if (detected) fail = fail + 1;
        // Another sequence
        send_bit(0); send_bit(1); send_bit(1); send_bit(0); send_bit(1);
        if (!detected) fail = fail + 1;
        // No match
        send_bit(0); send_bit(0); send_bit(0);
        if (detected) fail = fail + 1;
        if (fail == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail);
        $finish;
    end
endmodule
