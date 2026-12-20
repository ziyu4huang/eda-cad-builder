// SERV P&R/STA/ECP5 煙囪頂層:serv_rf_top #(.RESET_STRATEGY("NONE"), .WITH_CSR(0))
// - RESET_STRATEGY="NONE":無 reset FF(asap7 trimmed SEQ lib 只有純 DFF,
//   dfflibmap 找得到對應;i_rst 內部無 fanout,埠不外露)
// - WITH_CSR=0:RF 限 32 個 GPR,埠數最小化(ECP5 package IO 限制)
// - ext/MDU 介面未用,輸入綁定常數 → 綜合修剪;輸出懸空
`timescale 1ns/1ps
`default_nettype none
module serv_pnr_top (
    input  wire        clk,
    input  wire [31:0] i_ibus_rdt,
    input  wire        i_ibus_ack,
    input  wire [31:0] i_dbus_rdt,
    input  wire        i_dbus_ack,
    output wire [31:0] o_ibus_adr,
    output wire        o_ibus_cyc,
    // SERV 位址 [1:0] 結構上恆為 0(字組對齊,SERV RTL 直接給 2'b00);
    // 曝露 [31:2] 即可 — 若保留 32 位元,綜合會產生 2'h0 常數 assign,
    // OpenROAD reader 轉成 GROUND net(zero_),detailed_route 拒絕(DRT-0305)
    output wire [29:0] o_dbus_adr,
    output wire [31:0] o_dbus_dat,
    output wire [3:0]  o_dbus_sel,
    output wire        o_dbus_we,
    output wire        o_dbus_cyc
);
    wire [31:0] dbus_adr;

    serv_rf_top #(
        .RESET_STRATEGY("NONE"),
        .WITH_CSR(1'b0)
    ) cpu (
        .clk          (clk),
        .i_rst        (1'b0),
        .i_timer_irq  (1'b0),
        .o_ibus_adr   (o_ibus_adr),
        .o_ibus_cyc   (o_ibus_cyc),
        .i_ibus_rdt   (i_ibus_rdt),
        .i_ibus_ack   (i_ibus_ack),
        .o_dbus_adr   (dbus_adr),
        .o_dbus_dat   (o_dbus_dat),
        .o_dbus_sel   (o_dbus_sel),
        .o_dbus_we    (o_dbus_we),
        .o_dbus_cyc   (o_dbus_cyc),
        .i_dbus_rdt   (i_dbus_rdt),
        .i_dbus_ack   (i_dbus_ack),
        .o_ext_rs1    (),
        .o_ext_rs2    (),
        .o_ext_funct3 (),
        .i_ext_rd     (32'b0),
        .i_ext_ready  (1'b0),
        .o_mdu_valid  ()
    );

    assign o_dbus_adr = dbus_adr[31:2];
endmodule
