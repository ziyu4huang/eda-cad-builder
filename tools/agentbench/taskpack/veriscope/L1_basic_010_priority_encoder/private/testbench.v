`timescale 1ns/1ps
module tb_priority_encoder;
    reg [3:0] in;
    wire [1:0] out;
    wire valid;
    priority_encoder uut(.in(in), .out(out), .valid(valid));
    integer pass_count = 0;
    integer fail_count = 0;
    initial begin
        in=4'b0000; #10; if (valid===1'b0 && out===2'b00) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0001; #10; if (valid===1'b1 && out===2'b00) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0010; #10; if (valid===1'b1 && out===2'b01) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0100; #10; if (valid===1'b1 && out===2'b10) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b1000; #10; if (valid===1'b1 && out===2'b11) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0011; #10; if (valid===1'b1 && out===2'b01) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0110; #10; if (valid===1'b1 && out===2'b10) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b1111; #10; if (valid===1'b1 && out===2'b11) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b1010; #10; if (valid===1'b1 && out===2'b11) pass_count=pass_count+1; else fail_count=fail_count+1;
        in=4'b0101; #10; if (valid===1'b1 && out===2'b10) pass_count=pass_count+1; else fail_count=fail_count+1;
        if (fail_count==0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
