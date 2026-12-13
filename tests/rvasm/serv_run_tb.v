// D1 e2e TB:rvasm 產出的 serv_run.hex 由 SERV(RV32E)執行 — 迴圈求和 1..5
// + lui 0x1000 → dbus 寫出 0x100F @ 0x0 → PASS。匯流排模型同 serv_smoke_tb.v
// (零等待同步 RAM:negedge 算 ack/rdt、core posedge 取樣)。
// HEX_PATH 由 verify.sh 以 -D 注入。
`timescale 1ns/1ps
`default_nettype none
module tb_serv_run;
    reg clk = 0;
    always #5 clk = ~clk;

    reg rst = 1'b1;
    reg timer_irq = 1'b0;

    // 程式記憶體:$readmemh 載入 rvasm 產出(見 serv_run.S)
    reg [31:0] prog [0:10];
    initial begin
`ifdef HEX_PATH
        $readmemh(`HEX_PATH, prog);
`else
        $error("HEX_PATH 未定義(verify.sh 以 -D 注入)");
        $finish;
`endif
    end

    reg         ibus_ack_r = 1'b0;
    reg [31:0]  ibus_rdt_r = 32'b0;
    wire [31:0] ibus_adr;
    wire        ibus_cyc;

    reg         dbus_ack_r = 1'b0;
    reg [31:0]  dbus_rdt_r = 32'b0;
    wire [31:0] dbus_adr, dbus_dat;
    wire [3:0]  dbus_sel;
    wire        dbus_we, dbus_cyc;

    reg [31:0] dmem [0:255];
    integer wi;

    always @(negedge clk) begin
        ibus_ack_r <= ibus_cyc & ~ibus_ack_r;
        ibus_rdt_r <= (ibus_adr[31:2] < 11) ? prog[ibus_adr[31:2]] : 32'b0;
        dbus_ack_r <= dbus_cyc & ~dbus_ack_r;
        dbus_rdt_r <= dmem[dbus_adr[9:2]];
    end
    always @(posedge clk)
        if (dbus_cyc & dbus_we)
            for (wi = 0; wi < 4; wi = wi + 1)
                if (dbus_sel[wi]) dmem[dbus_adr[9:2]][wi*8 +: 8] <= dbus_dat[wi*8 +: 8];

    // 結果監看:sw 寫出 0x100F(= 1+2+3+4+5 + 0x1000)→ 迴圈與編碼全正確
    integer errors = 0;
    always @(posedge clk)
        if (dbus_cyc & dbus_we & (dbus_dat == 32'h0000100f) & (dbus_adr == 32'h0)) begin
            $display("PASS: dbus write 0x0000100f @ 0x0(組譯產出由 SERV 實跑正確)");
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
        // bit-serial:每指令 ~100-200 cycle;~25 指令 × 200 + 餘裕 = 200k cycle
        #2_000_000;
        $display("FAIL: timeout(dbus 未見 0x100f 寫出)");
        $finish;
    end
endmodule
