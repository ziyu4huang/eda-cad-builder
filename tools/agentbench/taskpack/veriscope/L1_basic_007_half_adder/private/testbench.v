`timescale 1ns/1ps
module tb_half_adder;
    reg a, b;
    wire sum, carry;
    half_adder uut(.a(a), .b(b), .sum(sum), .carry(carry));
    integer pass_count = 0;
    integer fail_count = 0;
    initial begin
        a=0; b=0; #10; if (sum===1'b0 && carry===1'b0) pass_count=pass_count+1; else fail_count=fail_count+1;
        a=0; b=1; #10; if (sum===1'b1 && carry===1'b0) pass_count=pass_count+1; else fail_count=fail_count+1;
        a=1; b=0; #10; if (sum===1'b1 && carry===1'b0) pass_count=pass_count+1; else fail_count=fail_count+1;
        a=1; b=1; #10; if (sum===1'b0 && carry===1'b1) pass_count=pass_count+1; else fail_count=fail_count+1;
        if (fail_count==0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
