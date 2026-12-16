`timescale 1ns/1ps
module tb_sat_adder;
    reg [3:0] a, b;
    wire [3:0] sum;
    wire overflow;
    sat_adder_4bit dut(.a(a), .b(b), .sum(sum), .overflow(overflow));
    integer i, j, pass_count, fail_count;
    reg [4:0] fs;
    reg exp_ovf;
    reg [3:0] exp_sum;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                a = i[3:0]; b = j[3:0]; #10;
                fs = i + j;
                exp_ovf = fs[4];
                exp_sum = exp_ovf ? 4'hF : fs[3:0];
                if (sum !== exp_sum || overflow !== exp_ovf) begin
                    fail_count = fail_count + 1;
                end else pass_count = pass_count + 1;
            end
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
