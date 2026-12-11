// SERV fusesoc e2e TB:以 servant_ram 同款零等待同步匯流排模型驅動 serv_rf_top
// 執行 addi/add/sw 程式;dbus 寫出 12(0xC)= x3 正確 → PASS
// 匯流排時序:TB 於 negedge 相位計算 ack/rdt(等效 servant_ram 的 posedge
// 暫存),core 於 posedge 取樣;ack 每次存取後回落一拍(同 canonical model)
`timescale 1ns/1ps
`default_nettype none
module tb_serv_smoke;
    reg clk = 0;
    always #5 clk = ~clk;

    reg rst = 1'b1;
    reg timer_irq = 1'b0;

    // 測試程式(見 README.md)
    reg [31:0] prog [0:4];
    initial begin
        prog[0] = 32'h00500093;   // addi x1, x0, 5
        prog[1] = 32'h00700113;   // addi x2, x0, 7
        prog[2] = 32'h002081b3;   // add  x3, x1, x2
        prog[3] = 32'h00302023;   // sw   x3, 0(x0)
        prog[4] = 32'h0000006f;   // jal  x0, 0(自跳)
    end

    // ---- ibus 模型(程式記憶體)----
    reg         ibus_ack_r = 1'b0;
    reg [31:0]  ibus_rdt_r = 32'b0;
    wire [31:0] ibus_adr;
    wire        ibus_cyc;

    // ---- dbus 模型(資料記憶體)----
    reg         dbus_ack_r = 1'b0;
    reg [31:0]  dbus_rdt_r = 32'b0;
    wire [31:0] dbus_adr, dbus_dat;
    wire [3:0]  dbus_sel;
    wire        dbus_we, dbus_cyc;

    reg [31:0] dmem [0:255];
    integer wi;

    // negedge 相位:計算下一拍的 ack/rdt(core 於 posedge 取樣)
    always @(negedge clk) begin
        ibus_ack_r <= ibus_cyc & ~ibus_ack_r;
        ibus_rdt_r <= (ibus_adr[31:2] < 5) ? prog[ibus_adr[31:2]] : 32'b0;
        dbus_ack_r <= dbus_cyc & ~dbus_ack_r;
        dbus_rdt_r <= dmem[dbus_adr[9:2]];
    end
    // 寫入在 posedge(dat/cyc/we 為 core 暫存輸出,取樣值穩定)
    always @(posedge clk)
        if (dbus_cyc & dbus_we)
            for (wi = 0; wi < 4; wi = wi + 1)
                if (dbus_sel[wi]) dmem[dbus_adr[9:2]][wi*8 +: 8] <= dbus_dat[wi*8 +: 8];

    // 結果監看:sw 寫出 12 → x1+x2 正確;PASS 即停(避免 timeout 蓋訊息)
    integer errors = 0;
    always @(posedge clk)
        if (dbus_cyc & dbus_we & (dbus_dat == 32'h0000000c) & (dbus_adr == 32'h0)) begin
            $display("PASS: dbus write 0x0000000c @ 0x0(x3 = x1+x2 = 12)");
            $finish;
        end

    serv_rf_top #(.WITH_CSR(1'b0)) dut (
        .clk          (clk),
        .i_rst        (rst),
        .i_timer_irq  (timer_irq),
        .o_ibus_adr   (ibus_adr),
        .o_ibus_cyc   (ibus_cyc),
        .i_ibus_rdt   (ibus_rdt_r),
        .i_ibus_ack   (ibus_ack_r),
        .o_dbus_adr   (dbus_adr),
        .o_dbus_dat   (dbus_dat),
        .o_dbus_sel   (dbus_sel),
        .o_dbus_we    (dbus_we),
        .o_dbus_cyc   (dbus_cyc),
        .i_dbus_rdt   (dbus_rdt_r),
        .i_dbus_ack   (dbus_ack_r),
        .o_ext_rs1    (),
        .o_ext_rs2    (),
        .o_ext_funct3 (),
        .i_ext_rd     (32'b0),
        .i_ext_ready  (1'b0),
        .o_mdu_valid  ()
    );

    initial begin
        repeat (4) @(posedge clk);
        rst <= 1'b0;
        // bit-serial:每指令 ~100-200 cycle;5 指令 + 餘裕 = 200k cycle 上限
        #2_000_000;
        $display("FAIL: timeout(dbus 未見 0xc 寫出)");
        $finish;
    end
endmodule
