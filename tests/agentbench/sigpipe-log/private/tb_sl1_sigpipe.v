// SL1 chaos fixture:印出 >200 行(>16KB)detail log 含首尾哨兵,供 SIGPIPE 場景斷言全量落盤
`timescale 1ns/1ps
`default_nettype none
module tb_sl1_sigpipe;
    reg  [7:0] a;
    wire [7:0] y;
    sl1_sigpipe_dut dut(.a(a), .y(y));
    integer i, errs;

    initial begin
        errs = 0;
        $display("SL1_LOG_BEGIN");
        for (i = 0; i < 220; i = i + 1) begin
            a = i[7:0];
            #1;
            if (y !== (a + 8'd1)) begin
                $display("FAIL: i=%0d y=%0d", i, y);
                errs = errs + 1;
            end
            $display("SL1_PAYLOAD line=%03d a=%03d y=%03d padding=0123456789abcdef0123456789abcdef0123456789abcdef", i, a, y);
        end
        $display("SL1_LOG_END count=%0d", i);
        if (errs == 0)
            $display("PASS: sigpipe full log");
        $finish;
    end
endmodule
