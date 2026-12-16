`timescale 1ns/1ps
module tb_or_gate;
    reg a, b;
    wire y;
    or_gate uut(.a(a), .b(b), .y(y));
    integer pass_count = 0;
    integer fail_count = 0;
    task check(input expected);
        begin
            #10;
            if (y === expected) pass_count = pass_count + 1;
            else fail_count = fail_count + 1;
        end
    endtask
    initial begin
        a=0; b=0; check(1'b0);
        a=0; b=1; check(1'b1);
        a=1; b=0; check(1'b1);
        a=1; b=1; check(1'b1);
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED");
        $finish;
    end
endmodule
