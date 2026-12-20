`timescale 1ns/1ps
module tb_mux4to1;
    reg [7:0] a, b, c, d;
    reg [1:0] sel;
    wire [7:0] y;
    mux4to1 uut(.a(a), .b(b), .c(c), .d(d), .sel(sel), .y(y));
    integer pass_count = 0;
    integer fail_count = 0;
    integer i;
    initial begin
        a = 8'hAA; b = 8'hBB; c = 8'hCC; d = 8'hDD;
        sel = 2'b00; #10; if (y===8'hAA) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b01; #10; if (y===8'hBB) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b10; #10; if (y===8'hCC) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b11; #10; if (y===8'hDD) pass_count=pass_count+1; else fail_count=fail_count+1;
        // More tests with different values
        a = 8'h12; b = 8'h34; c = 8'h56; d = 8'h78;
        sel = 2'b00; #10; if (y===8'h12) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b01; #10; if (y===8'h34) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b10; #10; if (y===8'h56) pass_count=pass_count+1; else fail_count=fail_count+1;
        sel = 2'b11; #10; if (y===8'h78) pass_count=pass_count+1; else fail_count=fail_count+1;
        if (fail_count==0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
