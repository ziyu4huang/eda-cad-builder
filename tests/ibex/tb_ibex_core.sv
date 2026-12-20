// tests/ibex/tb_ibex_core.sv — 讓 Ibex core 真的執行一段程式的最小 testbench
//
// 取代上游的 DV 環境(riscv-dv + riscv-tests + spike,皆需 cross toolchain):
// 指令/資料匯流排各接一個「立即授予、下一拍回資料」的記憶體 responder,
// 程式以手寫的 RV32I 機器碼直接載入,成功條件 = 核對資料匯流排寫出期望值。
//
// 程式(重置向量 = boot_addr_i + 0x80):
//   80: addi x1, x0, 10      0x00A00093
//   84: addi x2, x0, 32      0x02000113
//   88: add  x3, x1, x2      0x002081B3
//   8c: sw   x3, 0(x0)       0x00302023   → 資料寫入 addr 0 = 42
//   90: jal  x0, 0           0x0000006F   (停在此處)
//
// 只有 Verilator 吃得下這份 RTL(原因見 ibex_core.f 檔頭);TB 本身是純 SV-2012。
`timescale 1ns/1ps
module tb_ibex_core;
  localparam int unsigned EXPECT_ADDR = 32'h0;
  localparam int unsigned EXPECT_DATA = 32'd42;   // 10 + 32
  localparam int unsigned MAX_CYCLES  = 5000;
  localparam logic [31:0] RESET_VEC = 32'h80;
  // ⚠️ SV 的加法優先於移位(a >> 2 + 1 = a >> 3)— 先算好字組位址再索引
  localparam logic [31:0] RESET_WORD = RESET_VEC >> 2;

  logic clk = 1'b0;
  logic rst_n = 1'b0;

  logic        instr_req;
  logic        instr_gnt;
  logic        instr_rvalid;
  logic [31:0] instr_addr;
  logic [31:0] instr_rdata;

  logic        data_req;
  logic        data_gnt;
  logic        data_rvalid;
  logic        data_we;
  logic [3:0]  data_be;
  logic [31:0] data_addr;
  logic [31:0] data_wdata;
  logic [31:0] data_rdata;

  // ICache 關閉(參數預設),這些解包陣列埠在 TB 端不需要驅動值
  logic [ibex_pkg::IC_TAG_SIZE-1:0]  ic_tag_rdata  [ibex_pkg::IC_NUM_WAYS];
  logic [ibex_pkg::IC_LINE_SIZE-1:0] ic_data_rdata [ibex_pkg::IC_NUM_WAYS];

  // 暫存器檔在 core 外(Ibex v2.1 起由 ibex_top 例化)— TB 自己接一顆
  logic [4:0]  rf_raddr_a, rf_raddr_b, rf_waddr;
  logic [31:0] rf_wdata;
  logic        rf_we, rf_dummy_id, rf_dummy_wb;

  int unsigned cycles = 0;
  int          result = 0;   // 0 = 跑不完,1 = PASS,2 = 寫到錯的值

  // 記憶體以「字組位址」(位址 >> 2)為 key,與 RTL 的 instr_addr[31:2] / data_addr[31:2] 對齊
  logic [31:0] mem [logic [31:0]];

  initial begin
    mem[RESET_WORD + 0] = 32'h00A00093;
    mem[RESET_WORD + 1] = 32'h02000113;
    mem[RESET_WORD + 2] = 32'h002081B3;
    mem[RESET_WORD + 3] = 32'h00302023;
    mem[RESET_WORD + 4] = 32'h0000006F;
  end

  // ⚠️ 實例名必須是 u_ibex_core:ibex_controller.sv 的非法指令 $display 以向上階層名
  // u_ibex_core.hart_id_i 取 hart id(上游 DV 的實例名慣例)
  ibex_core u_ibex_core (
    .clk_i            (clk),
    .rst_ni           (rst_n),
    .rf_rdata_a_ecc_i (rf_rdata_a),
    .rf_rdata_b_ecc_i (rf_rdata_b),
    .hart_id_i        (32'h0),
    .boot_addr_i      (32'h0),
    .instr_req_o      (instr_req),
    .instr_gnt_i      (instr_gnt),
    .instr_rvalid_i   (instr_rvalid),
    .instr_addr_o     (instr_addr),
    .instr_rdata_i    (instr_rdata),
    .instr_err_i      (1'b0),
    .data_req_o       (data_req),
    .data_gnt_i       (data_gnt),
    .data_rvalid_i    (data_rvalid),
    .data_we_o        (data_we),
    .data_be_o        (data_be),
    .data_addr_o      (data_addr),
    .data_wdata_o     (data_wdata),
    .data_rdata_i     (data_rdata),
    .data_err_i       (1'b0),
    .dummy_instr_id_o (rf_dummy_id),
    .dummy_instr_wb_o (rf_dummy_wb),
    .rf_raddr_a_o     (rf_raddr_a),
    .rf_raddr_b_o     (rf_raddr_b),
    .rf_waddr_wb_o    (rf_waddr),
    .rf_we_wb_o       (rf_we),
    .rf_wdata_wb_ecc_o(rf_wdata),
    .ic_tag_req_o     (),
    .ic_tag_write_o   (),
    .ic_tag_addr_o    (),
    .ic_tag_wdata_o   (),
    .ic_tag_rdata_i   (ic_tag_rdata),
    .ic_data_req_o    (),
    .ic_data_write_o  (),
    .ic_data_addr_o   (),
    .ic_data_wdata_o  (),
    .ic_data_rdata_i  (ic_data_rdata),
    .ic_scr_key_valid_i(1'b0),
    .ic_scr_key_req_o (),
    .irq_software_i   (1'b0),
    .irq_timer_i      (1'b0),
    .irq_external_i   (1'b0),
    .irq_fast_i       (15'b0),
    .irq_nm_i         (1'b0),
    .irq_pending_o    (),
    .debug_req_i      (1'b0),
    .crash_dump_o     (),
    .double_fault_seen_o(),
    // core 認的是 Ibex 自己的 mubi 圖樣(不是 prim 的 MuBi4True)
    .fetch_enable_i   (ibex_pkg::IbexMuBiOn),
    .alert_minor_o    (),
    .alert_major_internal_o(),
    .alert_major_bus_o(),
    .core_busy_o      ()
  );

  logic [31:0] rf_rdata_a, rf_rdata_b;
  ibex_register_file_ff u_register_file (
    .clk_i         (clk),
    .rst_ni        (rst_n),
    .test_en_i     (1'b0),
    .dummy_instr_id_i(rf_dummy_id),
    .dummy_instr_wb_i(rf_dummy_wb),
    .raddr_a_i     (rf_raddr_a),
    .rdata_a_o     (rf_rdata_a),
    .raddr_b_i     (rf_raddr_b),
    .rdata_b_o     (rf_rdata_b),
    .waddr_a_i     (rf_waddr),
    .wdata_a_i     (rf_wdata),
    .we_a_i        (rf_we),
    .err_o         ()
  );

  always #5 clk = ~clk;

  // responder:立即授予(gnt = req),資料與 rvalid 一併在下一拍送回。
  // ⚠️ rdata 必須和 rvalid 同步暫存 — 若 rdata 做成對「當下位址」的組合邏輯,
  //    rvalid 到達時核內的位址已經推進,會讀到下一筆的資料
  logic [31:0] instr_rdata_q;
  logic [31:0] data_rdata_q;
  // 寫入的位址/位元啟用/資料都在「請求當拍」有效,rvalid 時一併帶回
  logic [31:0] data_rvalid_addr;
  logic        data_rvalid_we;
  logic [3:0]  data_rvalid_be;
  logic [31:0] data_rvalid_wdata;

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      instr_rvalid  <= 1'b0;
      instr_rdata_q <= '0;
    end else if (instr_req & instr_gnt) begin
      instr_rvalid  <= 1'b1;
      instr_rdata_q <= mem.exists(instr_addr[31:2]) ? mem[instr_addr[31:2]] : 32'h0;
    end else begin
      instr_rvalid  <= 1'b0;
    end
  end

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      data_rvalid      <= 1'b0;
      data_rvalid_addr <= '0;
      data_rvalid_we   <= 1'b0;
      data_rvalid_be   <= '0;
      data_rvalid_wdata<= '0;
      data_rdata_q     <= '0;
    end else if (data_req & data_gnt) begin
      data_rvalid      <= 1'b1;
      data_rvalid_addr <= data_addr;
      data_rvalid_we   <= data_we;
      data_rvalid_be   <= data_be;
      data_rvalid_wdata<= data_wdata;
      data_rdata_q     <= mem.exists(data_addr[31:2]) ? mem[data_addr[31:2]] : 32'h0;
    end else begin
      data_rvalid      <= 1'b0;
    end
  end

  always_comb begin
    instr_gnt = instr_req;
    data_gnt  = data_req;
  end
  assign instr_rdata = instr_rdata_q;
  assign data_rdata  = data_rdata_q;

  // 寫入:在 rvalid 當拍落記憶體並判定
  always_ff @(posedge clk) begin
    if (rst_n && data_rvalid && data_rvalid_we) begin
      if (data_rvalid_be[0]) mem[data_rvalid_addr[31:2]][7:0]   <= data_rvalid_wdata[7:0];
      if (data_rvalid_be[1]) mem[data_rvalid_addr[31:2]][15:8]  <= data_rvalid_wdata[15:8];
      if (data_rvalid_be[2]) mem[data_rvalid_addr[31:2]][23:16] <= data_rvalid_wdata[23:16];
      if (data_rvalid_be[3]) mem[data_rvalid_addr[31:2]][31:24] <= data_rvalid_wdata[31:24];
      if (data_rvalid_addr[31:2] == (EXPECT_ADDR >> 2) && result == 0) begin
        result <= (data_rvalid_wdata == EXPECT_DATA) ? 1 : 2;
      end
    end
  end

  initial begin
    repeat (4) @(posedge clk);
    rst_n <= 1'b1;
    wait (result != 0 || cycles >= MAX_CYCLES);
    @(posedge clk);
    if (result == 1)      $display("IBEX_PASS=1 (wrote %0d to 0x%h after %0d cycles)", EXPECT_DATA, EXPECT_ADDR, cycles);
    else if (result == 2) $display("IBEX_PASS=0 (wrong store data; expected %0d)", EXPECT_DATA);
    else                  $display("IBEX_PASS=0 (timeout after %0d cycles)", MAX_CYCLES);
    $finish;
  end
  always @(posedge clk) cycles <= cycles + 1;
endmodule
