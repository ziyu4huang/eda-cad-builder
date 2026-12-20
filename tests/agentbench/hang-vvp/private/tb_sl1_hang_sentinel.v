// SL1 chaos fixture:啟動後立即寫入哨兵行並進入無限迴圈,模擬 F3 掛死題(gcd_0023 同構)
`timescale 1ns/1ps
`default_nettype none
module tb_sl1_hang_sentinel;
    wire y;
    sl1_hang_dut dut(.y(y));
    initial begin
        $display("SL1_HANG_VVP_STARTED");
        $fflush;
        forever #1;
    end
endmodule
