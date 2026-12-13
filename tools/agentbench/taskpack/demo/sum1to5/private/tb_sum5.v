// verifier 專用 TB(sum1to5;agent 不可見)— 向量 n∈{0,1,5,9,15} → 0/1/15/45/120
`timescale 1ns/1ps
`default_nettype none
module tb_sum5;
    reg  [3:0] n;
    wire [7:0] y;
    sum1to5 dut(.n(n), .y(y));

    reg [3:0] tv [0:4];
    reg [7:0] ev [0:4];
    integer k, errors;

    initial begin
        tv[0] = 4'd0;  ev[0] = 8'd0;
        tv[1] = 4'd1;  ev[1] = 8'd1;
        tv[2] = 4'd5;  ev[2] = 8'd15;
        tv[3] = 4'd9;  ev[3] = 8'd45;
        tv[4] = 4'd15; ev[4] = 8'd120;
        errors = 0;
        for (k = 0; k < 5; k = k + 1) begin
            n = tv[k]; #1;
            if (y !== ev[k]) begin
                $display("FAIL: n=%0d y=%0d expect %0d", n, y, ev[k]);
                errors = errors + 1;
            end
        end
        if (errors == 0) $display("PASS: sum1to5 全向量正確");
        $finish;
    end
endmodule
