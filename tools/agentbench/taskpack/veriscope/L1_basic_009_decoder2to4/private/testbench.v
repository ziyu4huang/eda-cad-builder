`timescale 1ns/1ps
module tb_decoder2to4;
    reg [1:0] in;
    reg en;
    wire [3:0] out;
    decoder2to4 uut(.in(in), .en(en), .out(out));
    integer pass_count = 0;
    integer fail_count = 0;
    initial begin
        // Enable tests
        en=1; in=2'b00; #10; if (out===4'b0001) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=1; in=2'b01; #10; if (out===4'b0010) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=1; in=2'b10; #10; if (out===4'b0100) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=1; in=2'b11; #10; if (out===4'b1000) pass_count=pass_count+1; else fail_count=fail_count+1;
        // Disable tests
        en=0; in=2'b00; #10; if (out===4'b0000) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=0; in=2'b01; #10; if (out===4'b0000) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=0; in=2'b10; #10; if (out===4'b0000) pass_count=pass_count+1; else fail_count=fail_count+1;
        en=0; in=2'b11; #10; if (out===4'b0000) pass_count=pass_count+1; else fail_count=fail_count+1;
        if (fail_count==0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
