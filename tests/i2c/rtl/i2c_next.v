`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// i2c_next.v — I2C master controller, combinational next-state kernel (sv variant)
//
// Contract: tests/i2c/README.md (ports §2, registers §3, commands §4, timing
// model §5, state layout §6). This module is the single source of truth for the
// state layout; the register shell (rtl/i2c_master.v) is only
//     always @(posedge clk) state <= next_state;
// and the xls variant (xls/spec/i2c_next.x) implements the same function — the
// two are proven equivalent by formal/equiv_miter.v.
//
// Structure
//   next_state = rst ? RST_VAL : f(state, inputs)
//   outputs    = g(state)            (every SDA/SCL output is a flop)
// Open-drain semantics: scl_oe / sda_oe = 1 drives the line low, 0 releases it.
//
// Behaviour notes (details beyond the README table)
//   * A START written while the bus is not free sets BUSY and waits in IDLE
//     until both lines read high; CMD.STOP cancels such a pending START.
//   * ADDR / RD_NWR are sampled when the START actually begins on the bus.
//   * EN = 0 aborts immediately: engine to IDLE, lines released, BUSY cleared,
//     no flags set.
//   * A CMD written in the middle of a byte is ignored (only IDLE / HOLD act).
// -----------------------------------------------------------------------------
module i2c_next (
    input  wire         rst,
    input  wire [138:0] state,
    // I2C pins
    input  wire         scl_i,
    input  wire         sda_i,
    // APB3
    input  wire [7:0]   paddr,
    input  wire [31:0]  pwdata,
    input  wire         psel,
    input  wire         penable,
    input  wire         pwrite,
    // next state + outputs
    output wire [138:0] next_state,
    output wire [31:0]  prdata,
    output wire         pready,
    output wire         pslverr,
    output wire         scl_oe,
    output wire         sda_oe,
    output wire         irq
);

    // ------------------------------------------------------------------
    // State layout (LSB first). Width 139.
    // ------------------------------------------------------------------
    localparam W_STATE    = 139;
    // config
    localparam O_EN       = 0;    // 1
    localparam O_IE_DONE  = 1;    // 1
    localparam O_IE_NACK  = 2;    // 1
    localparam O_IE_ERR   = 3;    // 1
    localparam O_DIV_LOW  = 4;    // 16
    localparam O_DIV_HIGH = 20;   // 16
    localparam O_ADDR     = 36;   // 7
    localparam O_RD_NWR   = 43;   // 1
    localparam O_TXDATA   = 44;   // 8
    // engine latched
    localparam O_BYTE_PEND = 52;  // 1  a byte command is queued behind the address
    localparam O_PEND_RX   = 53;  // 1  direction of that queued byte
    localparam O_BYTE_RX   = 54;  // 1  direction of the byte on the bus (0 = master transmits)
    localparam O_ACK_CMD   = 55;  // 1  ACK bit the master drives at the end of a READ byte
    localparam O_STOP_AFTER = 56; // 1  STOP after the current byte
    // status
    localparam O_BUSY     = 57;   // 1
    localparam O_INT_DONE = 58;   // 1
    localparam O_INT_NACK = 59;   // 1
    localparam O_INT_ERR  = 60;   // 1
    localparam O_RXDATA   = 61;   // 8
    localparam O_PRDATA   = 69;   // 32
    // engine
    localparam O_FSM      = 101;  // 4
    localparam O_BIT_CNT  = 105;  // 4  0..7 data, 8 = ACK
    localparam O_SHR      = 109;  // 8
    localparam O_SCL_OE   = 117;  // 1
    localparam O_SDA_OE   = 118;  // 1
    localparam O_TICK     = 119;  // 16
    localparam O_SDA_META = 135;  // 1
    localparam O_SDA_SYNC = 136;  // 1
    localparam O_SCL_META = 137;  // 1
    localparam O_SCL_SYNC = 138;  // 1

    localparam S_IDLE      = 4'd0;
    localparam S_START_A   = 4'd1;
    localparam S_RSTART_A  = 4'd3;
    localparam S_RSTART_B  = 4'd4;
    localparam S_BIT_LOW   = 4'd5;
    localparam S_BIT_RISE  = 4'd6;
    localparam S_BIT_HIGH  = 4'd7;
    localparam S_HOLD      = 4'd8;
    localparam S_STOP_A    = 4'd9;
    localparam S_STOP_B    = 4'd10;
    localparam S_STOP_C    = 4'd11;

    // MSB first = bit 138 ... bit 0
    localparam [W_STATE-1:0] RST_VAL = {
        1'b0, 1'b0, 1'b0, 1'b0,          // scl_sync, scl_meta, sda_sync, sda_meta
        16'd0,                           // tick
        1'b0, 1'b0,                      // sda_oe, scl_oe
        8'd0,                            // shr
        4'd0,                            // bit_cnt
        S_IDLE,                          // fsm
        32'd0,                           // prdata_q
        8'd0,                            // rxdata
        1'b0, 1'b0, 1'b0,                // int_err, int_nack, int_done
        1'b0,                            // busy
        1'b0, 1'b0, 1'b0, 1'b0, 1'b0,    // stop_after, ack_cmd, byte_rx, pend_rx, byte_pend
        8'd0,                            // txdata
        1'b0, 7'd0,                      // rd_nwr, addr
        16'hFFFF, 16'hFFFF,              // div_high, div_low
        1'b0, 1'b0, 1'b0, 1'b0           // ie_err, ie_nack, ie_done, en
    };

    // ------------------------------------------------------------------
    // State slices
    // ------------------------------------------------------------------
    wire        en        = state[O_EN];
    wire        ie_done   = state[O_IE_DONE];
    wire        ie_nack   = state[O_IE_NACK];
    wire        ie_err    = state[O_IE_ERR];
    wire [15:0] div_low   = state[O_DIV_LOW +: 16];
    wire [15:0] div_high  = state[O_DIV_HIGH +: 16];
    wire [6:0]  addr      = state[O_ADDR +: 7];
    wire        rd_nwr    = state[O_RD_NWR];
    wire [7:0]  txdata    = state[O_TXDATA +: 8];
    wire        byte_pend = state[O_BYTE_PEND];
    wire        pend_rx   = state[O_PEND_RX];
    wire        byte_rx   = state[O_BYTE_RX];
    wire        ack_cmd   = state[O_ACK_CMD];
    wire        stop_after= state[O_STOP_AFTER];
    wire        busy      = state[O_BUSY];
    wire        int_done  = state[O_INT_DONE];
    wire        int_nack  = state[O_INT_NACK];
    wire        int_err   = state[O_INT_ERR];
    wire [7:0]  rxdata    = state[O_RXDATA +: 8];
    wire [31:0] prdata_q  = state[O_PRDATA +: 32];
    wire [3:0]  fsm       = state[O_FSM +: 4];
    wire [3:0]  bit_cnt   = state[O_BIT_CNT +: 4];
    wire [7:0]  shr       = state[O_SHR +: 8];
    wire        scl_oe_q  = state[O_SCL_OE];
    wire        sda_oe_q  = state[O_SDA_OE];
    wire [15:0] tick      = state[O_TICK +: 16];
    wire        sda_meta  = state[O_SDA_META];
    wire        sda_sync  = state[O_SDA_SYNC];
    wire        scl_meta  = state[O_SCL_META];
    wire        scl_sync  = state[O_SCL_SYNC];

    // ------------------------------------------------------------------
    // APB decode
    // ------------------------------------------------------------------
    wire        apb_wr   = psel & penable & pwrite;
    wire        apb_rd   = psel & ~penable & ~pwrite;     // SETUP of a read: latch prdata
        wire        wr_ctrl  = apb_wr & (paddr == 8'h00);
    wire        wr_div   = apb_wr & (paddr == 8'h08);
    wire        wr_addr  = apb_wr & (paddr == 8'h0C);
    wire        wr_tx    = apb_wr & (paddr == 8'h10);
    wire        wr_cmd   = apb_wr & (paddr == 8'h18);
    wire        wr_int   = apb_wr & (paddr == 8'h1C);
    // DIVIDER is only writable while the bus is idle: the phase timers count against it
    wire        wr_div_ok = wr_div & ~busy & (fsm == S_IDLE);

    // command strobes act only when enabled
    wire        cmd_start = wr_cmd & pwdata[0] & en;
    wire        cmd_write = wr_cmd & pwdata[1] & en;
    wire        cmd_read  = wr_cmd & pwdata[2] & en & ~pwdata[1];   // WRITE wins
    wire        cmd_ack   = pwdata[3];
    wire        cmd_stop  = wr_cmd & pwdata[4] & en;
    wire        cmd_go    = cmd_start | cmd_write | cmd_read | cmd_stop;   // a new command owns DONE

    // ------------------------------------------------------------------
    // Engine helpers
    // ------------------------------------------------------------------
    wire        bus_free   = sda_sync & scl_sync;
    wire [15:0] mid_tick   = {1'b0, div_high[15:1]};
    // robustness: the low phase needs a hold cycle plus a data-setup cycle, so the
    // engine never runs it shorter than 2 cycles (SDA moves one cycle after SCL falls,
    // SCL is released at least one cycle later). Monotone compares: a phase can never
    // stall if its target were to move.
    wire [15:0] eff_div_low = (div_low < 16'd2) ? 16'd2 : div_low;
    wire        end_low    = (tick >= eff_div_low);
    wire        end_high   = (tick >= div_high);
    wire        at_mid     = (tick == mid_tick);
    wire        ack_bit    = (bit_cnt == 4'd8);
    wire        master_tx  = ack_bit ? (byte_rx & ack_cmd) : ~byte_rx;  // master drives SDA this bit
    wire        tx_bit     = ack_bit ? 1'b0 : shr[7];                    // value driven (0 = low)

    reg  [3:0]  fsm_n;
    reg  [15:0] tick_n;
    reg  [3:0]  bit_cnt_n;
    reg  [7:0]  shr_n;
    reg         scl_oe_n;
    reg         sda_oe_n;
    reg         busy_n;
    reg         byte_pend_n;
    reg         pend_rx_n;
    reg         byte_rx_n;
    reg         ack_cmd_n;
    reg         stop_after_n;
    reg         set_done;
    reg         set_nack;
    reg  [7:0]  rxdata_n;

    always @* begin
        fsm_n        = fsm;
        tick_n       = tick;
        bit_cnt_n    = bit_cnt;
        shr_n        = shr;
        scl_oe_n     = scl_oe_q;
        sda_oe_n     = sda_oe_q;
        busy_n       = busy;
        byte_pend_n  = byte_pend;
        pend_rx_n    = pend_rx;
        byte_rx_n    = byte_rx;
        ack_cmd_n    = ack_cmd;
        stop_after_n = stop_after;
        set_done     = 1'b0;
        set_nack     = 1'b0;
        rxdata_n     = rxdata;

        case (fsm)
            S_IDLE: begin
                scl_oe_n = 1'b0;
                sda_oe_n = 1'b0;
                tick_n   = 16'd0;
                if (busy & bus_free & ~cmd_stop) begin   // CMD.STOP in this very cycle cancels the pending START
                    fsm_n     = S_START_A;
                    sda_oe_n  = 1'b1;                 // SDA falls while SCL is high
                    shr_n     = {addr, rd_nwr};
                    bit_cnt_n = 4'd0;
                end
            end
            S_START_A: begin                           // SDA low, SCL released : tHD:STA
                if (end_low) begin
                    fsm_n   = S_BIT_LOW;                // SCL falls; the first bit follows like any bit
                    scl_oe_n= 1'b1;
                    tick_n  = 16'd0;
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            S_BIT_LOW: begin                           // SCL low; SDA takes the bit after 1 cycle
                if (tick == 16'd1) begin
                    sda_oe_n = master_tx & ~tx_bit;
                end
                if (end_low) begin
                    fsm_n   = S_BIT_RISE;
                    scl_oe_n= 1'b0;
                    tick_n  = 16'd0;
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            S_BIT_RISE: begin                          // SCL released; wait for the line (stretch)
                tick_n = 16'd0;
                if (scl_sync) begin
                    fsm_n = S_BIT_HIGH;
                end
            end
            S_BIT_HIGH: begin                          // SDA sampled at mid-high
                if (at_mid) begin
                    if (ack_bit) begin
                        if (byte_rx) begin
                            rxdata_n = shr;
                        end else begin
                            set_nack = sda_sync;       // slave released SDA = NACK
                        end
                    end else begin
                        shr_n     = {shr[6:0], sda_sync};   // data bit
                    end
                end
                if (end_high) begin
                    tick_n   = 16'd0;
                    scl_oe_n = 1'b1;
                    if (ack_bit) begin                  // the counter reached 8 at the end of bit 7
                        bit_cnt_n = 4'd0;
                        if (byte_pend) begin           // the address byte: a queued byte follows, not DONE
                            fsm_n       = S_BIT_LOW;
                            byte_pend_n = 1'b0;
                            byte_rx_n   = pend_rx;
                            shr_n       = txdata;
                        end else if (stop_after) begin
                            fsm_n        = S_STOP_A;
                            sda_oe_n     = 1'b1;
                            stop_after_n = 1'b0;
                            set_done     = 1'b1;       // data byte complete, heading to STOP
                        end else begin
                            fsm_n = S_HOLD;
                            set_done = 1'b1;           // byte complete, bus held: ready for the next command
                        end
                    end else begin
                        fsm_n     = S_BIT_LOW;
                        bit_cnt_n = bit_cnt + 4'd1;
                    end
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            S_HOLD: begin                              // bus held: SCL low, SDA released
                sda_oe_n = 1'b0;
                tick_n   = 16'd0;
                if (cmd_start) begin
                    fsm_n = S_RSTART_A;
                end else if (cmd_write | cmd_read) begin
                    fsm_n        = S_BIT_LOW;
                    bit_cnt_n    = 4'd0;
                    byte_rx_n    = cmd_read;
                    ack_cmd_n    = cmd_ack;
                    stop_after_n = cmd_stop;
                    shr_n        = txdata;
                end else if (cmd_stop) begin
                    fsm_n   = S_STOP_A;
                    sda_oe_n= 1'b1;
                end
            end
            S_RSTART_A: begin                          // SCL low, SDA released
                if (end_low) begin
                    fsm_n   = S_RSTART_B;
                    scl_oe_n= 1'b0;
                    tick_n  = 16'd0;
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            S_RSTART_B: begin                          // SCL released; high for tSU:STA
                tick_n = scl_sync ? (tick + 16'd1) : 16'd0;
                if (scl_sync & end_low) begin
                    fsm_n     = S_START_A;             // SDA falls while SCL is high
                    sda_oe_n  = 1'b1;
                    tick_n    = 16'd0;
                    shr_n     = {addr, rd_nwr};
                    bit_cnt_n = 4'd0;
                end
            end
            S_STOP_A: begin                            // SCL low, SDA low : tSU:STO
                sda_oe_n = 1'b1;
                if (end_low) begin
                    fsm_n   = S_STOP_B;
                    scl_oe_n= 1'b0;
                    tick_n  = 16'd0;
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            S_STOP_B: begin                            // SCL released; high : tHIGH
                sda_oe_n = 1'b1;
                tick_n   = scl_sync ? (tick + 16'd1) : 16'd0;
                if (scl_sync & end_high) begin
                    fsm_n  = S_STOP_C;
                    tick_n = 16'd0;
                end
            end
            S_STOP_C: begin                            // SDA released while SCL high = STOP; tBUF
                sda_oe_n = 1'b0;
                scl_oe_n = 1'b0;
                if (end_low) begin
                    fsm_n    = S_IDLE;
                    busy_n   = 1'b0;
                    set_done = 1'b1;
                end else begin
                    tick_n = tick + 16'd1;
                end
            end
            default: begin                             // unreachable encodings: release everything
                fsm_n    = S_IDLE;
                scl_oe_n = 1'b0;
                sda_oe_n = 1'b0;
                busy_n   = 1'b0;
                tick_n   = 16'd0;
            end
        endcase

        // A START accepted in IDLE or HOLD latches the byte that may follow it.
        if (cmd_start & ((fsm == S_IDLE) | (fsm == S_HOLD))) begin
            busy_n       = 1'b1;
            byte_pend_n  = cmd_write | cmd_read;
            pend_rx_n    = cmd_read;
            ack_cmd_n    = cmd_ack;
            stop_after_n = cmd_stop;
            byte_rx_n   = 1'b0;                        // the address byte is always transmitted
        end
        // CMD.STOP in IDLE cancels a START that is still waiting for a free bus.
        if ((fsm == S_IDLE) & busy & cmd_stop) begin
            busy_n = 1'b0;
        end
        // EN = 0 aborts.
        if (~en) begin
            fsm_n    = S_IDLE;
            scl_oe_n = 1'b0;
            sda_oe_n = 1'b0;
            busy_n   = 1'b0;
            tick_n   = 16'd0;
        end
    end

    // ------------------------------------------------------------------
    // Read multiplexer (latched into prdata_q at the end of SETUP)
    // ------------------------------------------------------------------
    reg [31:0] rd_mux;
    always @* begin
        case (paddr)
            8'h00:   rd_mux = {28'd0, ie_err, ie_nack, ie_done, en};
            8'h04:   rd_mux = {28'd0, en, sda_sync, scl_sync, busy};
            8'h08:   rd_mux = {div_high, div_low};
            8'h0C:   rd_mux = {24'd0, rd_nwr, addr};
            8'h10:   rd_mux = 32'd0;                          // TXDATA: write-only
            8'h14:   rd_mux = {24'd0, rxdata};
            8'h18:   rd_mux = 32'd0;                          // CMD: strobe
            8'h1C:   rd_mux = {29'd0, int_err, int_nack, int_done};
            default: rd_mux = 32'd0;
        endcase
    end

    // ------------------------------------------------------------------
    // Next state assembly
    // ------------------------------------------------------------------
    wire [W_STATE-1:0] f_next;
    assign next_state = rst ? RST_VAL : f_next;

    assign f_next[O_EN]            = wr_ctrl ? pwdata[0] : en;
    assign f_next[O_IE_DONE]       = wr_ctrl ? pwdata[1] : ie_done;
    assign f_next[O_IE_NACK]       = wr_ctrl ? pwdata[2] : ie_nack;
    assign f_next[O_IE_ERR]        = wr_ctrl ? pwdata[3] : ie_err;
    assign f_next[O_DIV_LOW  +: 16] = wr_div_ok ? pwdata[15:0]  : div_low;
    assign f_next[O_DIV_HIGH +: 16] = wr_div_ok ? pwdata[31:16] : div_high;
    assign f_next[O_ADDR     +: 7]  = wr_addr ? pwdata[6:0]   : addr;
    assign f_next[O_RD_NWR]         = wr_addr ? pwdata[7]     : rd_nwr;
    assign f_next[O_TXDATA   +: 8]  = wr_tx   ? pwdata[7:0]   : txdata;

    assign f_next[O_BYTE_PEND]  = byte_pend_n;
    assign f_next[O_PEND_RX]    = pend_rx_n;
    assign f_next[O_BYTE_RX]    = byte_rx_n;
    assign f_next[O_ACK_CMD]    = ack_cmd_n;
    assign f_next[O_STOP_AFTER] = stop_after_n;

    assign f_next[O_BUSY]     = busy_n;
    assign f_next[O_INT_DONE] = (int_done | set_done) & ~(wr_int & pwdata[0]) & ~cmd_go;
    assign f_next[O_INT_NACK] = (int_nack | set_nack) & ~(wr_int & pwdata[1]);
    assign f_next[O_INT_ERR]  = int_err & ~(wr_int & pwdata[2]);
    assign f_next[O_RXDATA  +: 8]  = rxdata_n;
    assign f_next[O_PRDATA  +: 32] = apb_rd ? rd_mux : prdata_q;

    assign f_next[O_FSM     +: 4]  = fsm_n;
    assign f_next[O_BIT_CNT +: 4]  = bit_cnt_n;
    assign f_next[O_SHR     +: 8]  = shr_n;
    assign f_next[O_SCL_OE]        = scl_oe_n;
    assign f_next[O_SDA_OE]        = sda_oe_n;
    assign f_next[O_TICK    +: 16] = tick_n;
    assign f_next[O_SDA_META]      = sda_i;
    assign f_next[O_SDA_SYNC]      = sda_meta;
    assign f_next[O_SCL_META]      = scl_i;
    assign f_next[O_SCL_SYNC]      = scl_meta;

    // ------------------------------------------------------------------
    // Outputs
    // ------------------------------------------------------------------
    assign prdata   = prdata_q;
    assign pready   = 1'b1;
    assign pslverr  = 1'b0;
    assign scl_oe   = scl_oe_q;
    assign sda_oe   = sda_oe_q;
    assign irq      = (int_done & ie_done) | (int_nack & ie_nack) | (int_err & ie_err);

endmodule
