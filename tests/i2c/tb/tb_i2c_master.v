`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_i2c_master.v — self-checking testbench for the I2C master (pad-split core)
//
// Runs on iverilog (-g2012) and Verilator (--binary --timing). The bus is
// resolved in the testbench, no tri-state anywhere:
//     scl_pin = ~(dut.scl_oe | u_bfm.scl_low)      sda_pin = ~(dut.sda_oe | u_bfm.sda_low)
//
// Every check increments `checks`; a failed one also increments `errors`:
//   - protocol / data against the slave model's log (directed + seeded random)
//   - register behaviour (RO / WO / W1C / irq level / pready / pslverr)
//   - UM10204 minimums measured on the pins. Master-drive timing is evaluated
//     at negedge clk (settled view; the change happened 5 ns earlier, at the
//     posedge), so simultaneous scl_oe / sda_oe changes cannot race:
//       tLOW  tHIGH  tHD:STA  tSU:DAT  tHD:DAT(max)  tSU:STO  tBUF
//       "SDA changes while SCL is high outside START / STOP" (protocol)
// Summary line: PASS checks=N errors=0   (anything else is a FAIL)
// -----------------------------------------------------------------------------
module tb_i2c_master;

    reg clk;
    reg rst;
    always #5 clk = ~clk;                       // 100 MHz

    // ---- APB3 ----
    reg  [7:0]  paddr;
    reg  [31:0] pwdata;
    reg         psel;
    reg         penable;
    reg         pwrite;
    wire [31:0] prdata;
    wire        pready;
    wire        pslverr;
    wire        irq;

    // ---- bus (pad split, wired-AND) ----
    wire        scl_oe;
    wire        sda_oe;
    wire        bfm_sda_low;
    wire        bfm_scl_low;
    wire        scl_pin = ~(scl_oe | bfm_scl_low);
    wire        sda_pin = ~(sda_oe | bfm_sda_low);

    // ---- slave model knobs ----
    reg  [6:0]  bfm_addr     = 7'h50;
    reg         bfm_ack_addr;
    reg  [7:0]  bfm_nack;
    reg  [31:0] bfm_stretch;
    wire [7:0]  bfm_rx_count;
    wire [7:0]  bfm_tx_count;
    wire [31:0] bfm_start_count;
    wire [31:0] bfm_stop_count;
    wire        bfm_addr_rw;
    wire [7:0]  bfm_rx_data [0:63];
    reg  [7:0]  bfm_tx_data [0:63];
    wire        bfm_ack_log [0:63];

    // ---- register map ----
    localparam [7:0] R_CTRL   = 8'h00;
    localparam [7:0] R_STATUS = 8'h04;
    localparam [7:0] R_DIV    = 8'h08;
    localparam [7:0] R_ADDR   = 8'h0C;
    localparam [7:0] R_TX     = 8'h10;
    localparam [7:0] R_RX     = 8'h14;
    localparam [7:0] R_CMD    = 8'h18;
    localparam [7:0] R_INT    = 8'h1C;
    localparam [31:0] C_START = 32'h1;
    localparam [31:0] C_WRITE = 32'h2;
    localparam [31:0] C_READ  = 32'h4;
    localparam [31:0] C_ACK   = 32'h8;
    localparam [31:0] C_STOP  = 32'h10;
    localparam [31:0] F_DONE  = 32'h1;
    localparam [31:0] F_NACK  = 32'h2;
    localparam [31:0] CTRL_EN = 32'h1;
    localparam [31:0] CTRL_IE_DONE = 32'h2;
    localparam [31:0] CTRL_IE_NACK = 32'h4;

    // engine FSM encoding (peeked only for the "SDA changes only while SCL low" rule)
    localparam [3:0] FS_START_A = 4'd1;
    localparam [3:0] FS_STOP_C  = 4'd11;
    wire [3:0] dut_fsm = dut.state[101 +: 4];

    // ---- score board ----
    integer checks = 0;
    integer errors = 0;

    i2c_master dut (
        .clk     (clk),
        .rst     (rst),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .prdata  (prdata),
        .pready  (pready),
        .pslverr (pslverr),
        .scl_i   (scl_pin),
        .scl_oe  (scl_oe),
        .sda_i   (sda_pin),
        .sda_oe  (sda_oe),
        .irq     (irq)
    );

    i2c_slave_bfm u_bfm (
        .clk            (clk),
        .rst            (rst),
        .scl_pin        (scl_pin),
        .sda_pin        (sda_pin),
        .sda_low        (bfm_sda_low),
        .scl_low        (bfm_scl_low),
        .addr           (bfm_addr),
        .ack_addr       (bfm_ack_addr),
        .nack_on_rx     (bfm_nack),
        .stretch_cycles (bfm_stretch),
        .rx_data        (bfm_rx_data),
        .rx_count       (bfm_rx_count),
        .tx_data        (bfm_tx_data),
        .tx_count       (bfm_tx_count),
        .master_ack_log (bfm_ack_log),
        .start_count    (bfm_start_count),
        .stop_count     (bfm_stop_count),
        .addr_rw        (bfm_addr_rw)
    );

    // ------------------------------------------------------------------------
    // Checks
    // ------------------------------------------------------------------------
    task chk(input [31:0] got, input [31:0] exp, input [8*48-1:0] name);
        begin
            checks = checks + 1;
            if (got !== exp) begin
                errors = errors + 1;
                $display("FAIL %0s: got 0x%08h expected 0x%08h @%0t", name, got, exp, $time);
            end
        end
    endtask

    task check_min(input real got, input real minv, input [8*16-1:0] name);
        begin
            checks = checks + 1;
            if (got < minv) begin
                errors = errors + 1;
                $display("FAIL %0s: got %0.1f ns < min %0.1f ns @%0t", name, got, minv, $time);
            end
        end
    endtask

    task check_range(input real got, input real lo, input real hi, input [8*16-1:0] name);
        begin
            checks = checks + 1;
            if ((got < lo) || (got > hi)) begin
                errors = errors + 1;
                $display("FAIL %0s: got %0.1f ns not in [%0.1f, %0.1f] @%0t", name, got, lo, hi, $time);
            end
        end
    endtask

    // ------------------------------------------------------------------------
    // APB3 driver (zero wait state)
    // ------------------------------------------------------------------------
    task apb_write(input [7:0] a, input [31:0] d);
        begin
            @(negedge clk); psel <= 1'b1; penable <= 1'b0; pwrite <= 1'b1; paddr <= a; pwdata <= d;
            @(negedge clk); penable <= 1'b1;
            @(negedge clk); psel <= 1'b0; penable <= 1'b0;
        end
    endtask

    task apb_read(input [7:0] a, output [31:0] d);
        begin
            @(negedge clk); psel <= 1'b1; penable <= 1'b0; pwrite <= 1'b0; paddr <= a;
            @(negedge clk); penable <= 1'b1;
            @(negedge clk); d = prdata; psel <= 1'b0; penable <= 1'b0;
            checks = checks + 1;
            if (pready !== 1'b1) begin
                errors = errors + 1;
                $display("FAIL pready low during ACCESS @%0t", $time);
            end
            checks = checks + 1;
            if (pslverr !== 1'b0) begin
                errors = errors + 1;
                $display("FAIL pslverr high @%0t", $time);
            end
        end
    endtask

    // ------------------------------------------------------------------------
    // Bus / flag waits with a guard (the testbench never hangs)
    // ------------------------------------------------------------------------
    localparam integer GUARD_CYCLES = 3000000;

    task wait_idle;
        reg [31:0] d;
        integer guard;
        reg ok;
        begin
            ok = 1'b0;
            for (guard = 0; (guard < GUARD_CYCLES) && !ok; guard = guard + 1) begin
                apb_read(R_STATUS, d);
                if ((d & 32'h1) === 32'h0) ok = 1'b1;
            end
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                $display("FAIL timeout waiting for BUSY=0 @%0t", $time);
            end
        end
    endtask

    task wait_done;
        reg [31:0] d;
        integer guard;
        reg ok;
        begin
            ok = 1'b0;
            for (guard = 0; (guard < GUARD_CYCLES) && !ok; guard = guard + 1) begin
                apb_read(R_INT, d);
                if ((d & 32'h1) === 32'h1) ok = 1'b1;
            end
            checks = checks + 1;
            if (!ok) begin
                errors = errors + 1;
                $display("FAIL timeout waiting for DONE @%0t", $time);
            end
        end
    endtask

    // ------------------------------------------------------------------------
    // Timing monitor (settled view)
    // ------------------------------------------------------------------------
    real T_HDSTA, T_LOW, T_HIGH, T_SUDAT, T_HDDAT_MAX, T_SUSTO, T_BUF;
    real t_scl_low, t_scl_rise, t_sda_change, t_start, t_stop, now_t, hd;
    reg  scl_oe_q, sda_oe_q, start_armed, stop_armed;

    task mon_reset;
        begin
            scl_oe_q    = 1'b0;
            sda_oe_q    = 1'b0;
            start_armed = 1'b0;
            stop_armed  = 1'b0;
            t_scl_low   = 0.0;
            t_scl_rise  = 0.0;
            t_sda_change= 0.0;
            t_start     = 0.0;
            t_stop      = 0.0;
        end
    endtask

    task mon_step;
        begin
            now_t = $realtime - 5.0;                 // the posedge where the change happened
            if (scl_oe && !scl_oe_q) begin           // master pulls SCL low
                t_scl_low = now_t;
                if (start_armed) begin
                    check_min(now_t - t_start, T_HDSTA, "tHD:STA");
                    start_armed = 1'b0;
                end
            end
            if (sda_oe != sda_oe_q) begin
                if (scl_pin) begin                                     // SCL high: only START or STOP may change SDA
                    if (sda_oe && (dut_fsm == FS_START_A)) begin       // START
                        if (stop_armed) check_min(now_t - t_stop, T_BUF, "tBUF");
                        t_start = now_t; start_armed = 1'b1; stop_armed = 1'b0;
                    end else if (!sda_oe && (dut_fsm == FS_STOP_C)) begin // STOP
                        check_min(now_t - t_scl_rise, T_SUSTO, "tSU:STO");
                        t_stop = now_t; stop_armed = 1'b1; start_armed = 1'b0;
                    end else begin
                        checks = checks + 1;
                        errors  = errors + 1;
                        $display("FAIL protocol: SDA changes while SCL is high outside START/STOP (fsm=%0d) @%0t", dut_fsm, $time);
                    end
                end else begin                        // data change while SCL low
                    hd = now_t - t_scl_low;
                    check_range(hd, 0.0, T_HDDAT_MAX, "tHD:DAT");
                    t_sda_change = now_t;
                end
            end
            scl_oe_q = scl_oe;
            sda_oe_q = sda_oe;
        end
    endtask

    task scl_rise_step;
        begin
            t_scl_rise = $realtime;
            if (t_scl_low > 0.0) begin
                check_min(t_scl_rise - t_scl_low, T_LOW, "tLOW");
                if (t_sda_change > t_scl_low)
                    check_min(t_scl_rise - t_sda_change, T_SUDAT, "tSU:DAT");
            end
        end
    endtask

    task scl_fall_step;
        begin
            if (t_scl_rise > 0.0)
                check_min($realtime - t_scl_rise, T_HIGH, "tHIGH");
        end
    endtask

    always @(negedge clk) begin
        if (rst) mon_reset;
        else     mon_step;
    end

    always @(posedge scl_pin) if (!rst) scl_rise_step;

    always @(negedge scl_pin) if (!rst) scl_fall_step;

    // ------------------------------------------------------------------------
    // Setup helpers
    // ------------------------------------------------------------------------
    task reset_all;
        begin
            rst = 1'b1;
            repeat (4) @(negedge clk);
            rst = 1'b0;
            repeat (6) @(negedge clk);               // synchronisers settle
        end
    endtask

    // mode 0 = Standard, 1 = Fast, 2 = Fast-Plus (DIVIDER examples of the spec §5)
    task set_mode(input integer m);
        begin
            case (m)
                0: begin apb_write(R_DIV, {16'd499, 16'd499}); T_HDSTA = 4000.0; T_LOW = 4700.0; T_HIGH = 4000.0; T_SUDAT = 250.0; T_HDDAT_MAX = 3450.0; T_SUSTO = 4000.0; T_BUF = 4700.0; end
                1: begin apb_write(R_DIV, {16'd99,  16'd149}); T_HDSTA = 600.0;  T_LOW = 1300.0; T_HIGH = 600.0;  T_SUDAT = 100.0; T_HDDAT_MAX = 900.0;  T_SUSTO = 600.0;  T_BUF = 1300.0; end
                default: begin apb_write(R_DIV, {16'd39, 16'd59}); T_HDSTA = 260.0; T_LOW = 500.0; T_HIGH = 260.0; T_SUDAT = 50.0; T_HDDAT_MAX = 260.0; T_SUSTO = 260.0; T_BUF = 500.0; end
            endcase
        end
    endtask

    task init_core(input integer m);
        begin
            bfm_ack_addr = 1'b1;
            bfm_nack     = 8'd0;
            bfm_stretch  = 32'd0;
            reset_all;
            set_mode(m);
            apb_write(R_ADDR, {24'd0, 1'b0, bfm_addr});
            apb_write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK);
        end
    endtask

    task clear_flags;
        reg [31:0] d;
        begin
            apb_write(R_INT, 32'h7);
            apb_read(R_INT, d);
            chk(d, 32'd0, "flags cleared");
            chk({31'd0, irq}, 32'd0, "irq low after clear");
        end
    endtask

    // one data byte (the transaction is already open): WRITE
    task write_byte(input [7:0] d, input stop);
        begin
            apb_write(R_TX, {24'd0, d});
            apb_write(R_CMD, C_WRITE | (stop ? C_STOP : 32'd0));
            if (stop) wait_idle; else wait_done;
        end
    endtask

    // one data byte (the transaction is already open): READ
    task read_byte(input ack, input stop, output [7:0] d);
        reg [31:0] r;
        begin
            apb_write(R_CMD, C_READ | (ack ? C_ACK : 32'd0) | (stop ? C_STOP : 32'd0));
            if (stop) wait_idle; else wait_done;
            apb_read(R_RX, r);
            d = 8'(r & 32'hFF);
        end
    endtask

    task open_write;
        begin
            apb_write(R_ADDR, {24'd0, 1'b0, bfm_addr});
        end
    endtask

    task open_read;
        begin
            apb_write(R_ADDR, {24'd0, 1'b1, bfm_addr});
        end
    endtask

    task check_flags(input [31:0] exp);
        reg [31:0] d;
        begin
            apb_read(R_INT, d);
            chk(d & 32'h7, exp, "INT_STAT");
        end
    endtask

    // ------------------------------------------------------------------------
    // Tests
    // ------------------------------------------------------------------------
    reg [31:0] d32;
    reg [7:0]  wdata [0:7];
    reg [7:0]  rdata [0:7];
    integer i, n, rw, t;
    integer k;                           // loop variable private to the burst tasks
    integer seed;
    reg [31:0] rx0, tx0, sc0, pc0;

    task test_reset_state;
        begin
            chk({31'd0, scl_oe}, 32'd0, "after reset: SCL released");
            chk({31'd0, sda_oe}, 32'd0, "after reset: SDA released");
            apb_read(R_STATUS, d32);
            chk(d32 & 32'hF, 32'hE, "STATUS = EN,SDA,SCL high,BUSY=0");
            apb_read(R_INT, d32);
            chk(d32, 32'd0, "INT_STAT = 0");
            chk({31'd0, irq}, 32'd0, "irq low");
        end
    endtask

    // burst write of n bytes from wdata, opened with START, closed with STOP
    task burst_write(input integer nn);
        begin
            rx0 = {24'd0, bfm_rx_count}; sc0 = bfm_start_count; pc0 = bfm_stop_count;
            open_write;
            apb_write(R_TX, {24'd0, wdata[0]});
            apb_write(R_CMD, C_START | C_WRITE | ((nn == 1) ? C_STOP : 32'd0));
            if (nn == 1) wait_idle; else wait_done;
            for (k = 1; k < nn; k = k + 1) begin
                write_byte(wdata[k], (k == nn - 1));
            end
            chk({24'd0, bfm_rx_count} - rx0, nn, "burst write: byte count");
            chk(bfm_start_count - sc0, 32'd1, "burst write: one START");
            chk(bfm_stop_count - pc0, 32'd1, "burst write: one STOP");
            for (k = 0; k < nn; k = k + 1)
                chk({24'd0, bfm_rx_data[k]}, {24'd0, wdata[k]}, "burst write: data");
        end
    endtask

    // burst read of n bytes into rdata, opened with START, last byte NACKed, closed with STOP
    task burst_read(input integer nn);
        begin
            tx0 = {24'd0, bfm_tx_count}; sc0 = bfm_start_count; pc0 = bfm_stop_count;
            open_read;
            apb_write(R_CMD, C_START | C_READ | ((nn == 1) ? (32'd0 | C_STOP) : C_ACK));
            if (nn == 1) wait_idle; else wait_done;
            apb_read(R_RX, d32); rdata[0] = d32[7:0];
            for (k = 1; k < nn; k = k + 1)
                read_byte((k != nn - 1), (k == nn - 1), rdata[k]);
            chk({24'd0, bfm_tx_count} - tx0, nn, "burst read: byte count");
            chk(bfm_start_count - sc0, 32'd1, "burst read: one START");
            chk(bfm_stop_count - pc0, 32'd1, "burst read: one STOP");
            for (k = 0; k < nn; k = k + 1)
                chk({24'd0, rdata[k]}, {24'd0, bfm_tx_data[k]}, "burst read: data");
            chk({31'd0, bfm_addr_rw}, 32'd1, "burst read: R/W bit seen by slave");
        end
    endtask

    task test_single_write;
        begin
            wdata[0] = 8'hA5;
            burst_write(1);
            chk({31'd0, bfm_addr_rw}, 32'd0, "single write: W");
            check_flags(F_DONE);
            chk({31'd0, irq}, 32'd1, "irq asserted (IE_DONE)");
            clear_flags;
        end
    endtask

    task test_burst_write;
        begin
            wdata[0] = 8'h11; wdata[1] = 8'h22; wdata[2] = 8'h33; wdata[3] = 8'h44;
            burst_write(4);
            check_flags(F_DONE);
            clear_flags;
        end
    endtask

    task test_read;
        begin
            bfm_tx_data[0] = 8'h5A; bfm_tx_data[1] = 8'hC3; bfm_tx_data[2] = 8'h3C;
            burst_read(3);
            chk({31'd0, bfm_ack_log[0]}, 32'd1, "read: byte0 ACKed");
            chk({31'd0, bfm_ack_log[1]}, 32'd1, "read: byte1 ACKed");
            chk({31'd0, bfm_ack_log[2]}, 32'd0, "read: byte2 NACKed");
            check_flags(F_DONE);
            clear_flags;
        end
    endtask

    task test_repeated_start;
        begin
            sc0 = bfm_start_count; pc0 = bfm_stop_count;
            open_write;
            apb_write(R_TX, {24'd0, 8'h77});
            apb_write(R_CMD, C_START | C_WRITE);
            wait_done;
            open_read;
            apb_write(R_CMD, C_START | C_READ | C_STOP);      // repeated START, 1 byte, NACK, STOP
            wait_idle;
            apb_read(R_RX, d32);
            chk({24'd0, d32[7:0]}, {24'd0, bfm_tx_data[0]}, "repeated start: read data");
            chk(bfm_start_count - sc0, 32'd2, "repeated start: two STARTs");
            chk(bfm_stop_count - pc0, 32'd1, "repeated start: one STOP");
            chk({24'd0, bfm_rx_data[0]}, {24'd0, 8'h77}, "repeated start: written data");
            check_flags(F_DONE);
            clear_flags;
        end
    endtask

    task test_addr_nack;
        begin
            bfm_ack_addr = 1'b0;
            rx0 = {24'd0, bfm_rx_count}; sc0 = bfm_start_count; pc0 = bfm_stop_count;
            wdata[0] = 8'h5A;
            open_write;
            apb_write(R_TX, {24'd0, wdata[0]});
            apb_write(R_CMD, C_START | C_WRITE | C_STOP);
            wait_idle;
            chk({24'd0, bfm_rx_count} - rx0, 32'd0, "address NACK: no data accepted");
            chk(bfm_start_count - sc0, 32'd1, "address NACK: one START");
            chk(bfm_stop_count - pc0, 32'd1, "address NACK: master still STOPs");
            check_flags(F_DONE | F_NACK);
            chk({31'd0, irq}, 32'd1, "irq on NACK (IE_NACK)");
            bfm_ack_addr = 1'b1;
            clear_flags;
        end
    endtask

    task test_data_nack;
        begin
            bfm_nack = 8'b0000_0100;                        // third data byte
            wdata[0] = 8'h01; wdata[1] = 8'h02; wdata[2] = 8'h03;
            burst_write(3);
            check_flags(F_DONE | F_NACK);
            bfm_nack = 8'd0;
            clear_flags;
        end
    endtask

    task test_clock_stretch;
        begin
            bfm_stretch = 32'd200;                          // 2 us at every slave-driven bit
            wdata[0] = 8'hDE; wdata[1] = 8'hAD;
            burst_write(2);
            bfm_tx_data[0] = 8'hBE; bfm_tx_data[1] = 8'hEF;
            burst_read(2);
            bfm_stretch = 32'd0;
            check_flags(F_DONE);
            clear_flags;
        end
    endtask

    task test_en_gate;
        begin
            sc0 = bfm_start_count;
            apb_write(R_CTRL, CTRL_IE_DONE | CTRL_IE_NACK);  // EN = 0
            apb_write(R_TX, {24'd0, 8'h99});
            apb_write(R_CMD, C_START | C_WRITE | C_STOP);
            apb_write(R_CMD, C_WRITE);
            apb_write(R_CMD, C_STOP);
            repeat (50) @(negedge clk);
            apb_read(R_STATUS, d32);
            chk(d32 & 32'h1, 32'd0, "EN=0: BUSY stays 0");
            chk(bfm_start_count - sc0, 32'd0, "EN=0: no START on the bus");
            chk({31'd0, scl_oe}, 32'd0, "EN=0: SCL released");
            chk({31'd0, sda_oe}, 32'd0, "EN=0: SDA released");
            apb_write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK);
        end
    endtask

    task test_regs;
        begin
            apb_read(R_TX, d32);   chk(d32, 32'd0, "TXDATA reads 0");
            apb_read(R_CMD, d32);  chk(d32, 32'd0, "CMD reads 0");
            apb_write(R_STATUS, 32'hFFFF_FFFF);
            apb_read(R_STATUS, d32); chk(d32 & 32'hF, 32'hE, "STATUS ignores writes");
            apb_write(R_DIV, 32'h1234_5678);
            apb_read(R_DIV, d32);  chk(d32, 32'h1234_5678, "DIVIDER rw");
            apb_write(R_ADDR, 32'h0000_00FF);
            apb_read(R_ADDR, d32); chk(d32 & 32'hFF, 32'hFF, "ADDR rw (7 bits + R/W)");
            apb_write(R_CTRL, 32'h0000_000F);
            apb_read(R_CTRL, d32); chk(d32 & 32'hF, 32'hF, "CTRL rw");
            apb_write(R_CTRL, CTRL_EN | CTRL_IE_DONE | CTRL_IE_NACK);
            apb_write(R_ADDR, {24'd0, 1'b0, bfm_addr});
            apb_write(R_INT, 32'h7); apb_read(R_INT, d32); chk(d32, 32'd0, "INT_STAT W1C");
            apb_read(8'h20, d32);  chk(d32, 32'd0, "unmapped address reads 0");
            apb_write(8'h20, 32'hDEAD_BEEF);                 // must be ignored
            apb_read(R_CTRL, d32); chk(d32 & 32'hF, 32'h7, "unmapped write ignored");
            set_mode(1);                                      // restore timing for later tests
        end
    endtask

    task test_reset_midway;
        begin
            bfm_stretch = 32'd100000;                        // slave holds SCL for 1 ms at the ACK
            open_write;
            apb_write(R_TX, {24'd0, 8'h42});
            apb_write(R_CMD, C_START | C_WRITE | C_STOP);
            repeat (6000) @(negedge clk);                   // 60 us: the master is parked in the stretched ACK bit
            chk({31'd0, scl_oe}, 32'd0, "stretched: master released SCL");
            reset_all;
            chk({31'd0, scl_oe}, 32'd0, "reset midway: SCL released");
            chk({31'd0, sda_oe}, 32'd0, "reset midway: SDA released");
            apb_read(R_STATUS, d32);
            chk(d32 & 32'hF, 32'h6, "reset midway: EN=0 lines high BUSY=0");
            bfm_stretch = 32'd0;
            init_core(1);
        end
    endtask

    task test_random;
        reg       exp_nack;
        begin
            seed = 32'h5EED_1234;
            for (t = 0; t < 24; t = t + 1) begin
                n  = 1 + ({$random(seed)} % 4);
                rw = {$random(seed)} % 2;
                clear_flags;
                if (rw == 0) begin
                    bfm_nack = 8'($random(seed));
                    exp_nack = 1'b0;
                    for (i = 0; i < n; i = i + 1) begin
                        wdata[i] = 8'($random(seed));
                        if (bfm_nack[i]) exp_nack = 1'b1;
                    end
                    burst_write(n);
                    check_flags(F_DONE | (exp_nack ? F_NACK : 32'd0));
                end else begin
                    for (i = 0; i < n; i = i + 1)
                        bfm_tx_data[i] = 8'($random(seed));
                    burst_read(n);
                    check_flags(F_DONE);
                end
            end
            bfm_nack = 8'd0;
        end
    endtask

    initial begin
        clk = 1'b0; rst = 1'b1;
        paddr = 8'd0; pwdata = 32'd0; psel = 1'b0; penable = 1'b0; pwrite = 1'b0;
        bfm_ack_addr = 1'b1; bfm_nack = 8'd0; bfm_stretch = 32'd0;
    end

    task mark(input [8*24-1:0] name);
        begin
            $display("-- %0s @%0t (checks=%0d errors=%0d)", name, $time, checks, errors);
        end
    endtask

    // ------------------------------------------------------------------------
    // Main
    // ------------------------------------------------------------------------
    initial begin
        reset_all;
        apb_read(R_DIV, d32);   chk(d32, 32'hFFFF_FFFF, "DIVIDER reset value");
        apb_read(R_STATUS, d32); chk(d32 & 32'hF, 32'h6, "STATUS reset: EN=0 lines high");
        apb_read(R_CTRL, d32);  chk(d32, 32'd0, "CTRL reset value");
        apb_read(R_ADDR, d32);  chk(d32, 32'd0, "ADDR reset value");
        init_core(1);
        test_reset_state;
        mark("single_write");    test_single_write;
        mark("burst_write");     test_burst_write;
        mark("read");            test_read;
        mark("repeated_start"); test_repeated_start;
        mark("addr_nack");       test_addr_nack;
        mark("data_nack");       test_data_nack;
        mark("clock_stretch");   test_clock_stretch;
        mark("en_gate");         test_en_gate;
        mark("regs");            test_regs;
        // every mode: timing minimums on the pins
        for (i = 0; i < 3; i = i + 1) begin
            mark("mode_sweep"); init_core(i);
            wdata[0] = 8'h10 + 8'(i);
            burst_write(1);
            bfm_tx_data[0] = 8'hA0 + i[7:0];
            burst_read(1);
            clear_flags;
        end
        mark("reset_midway");    test_reset_midway;
        init_core(2);
        mark("random");          test_random;

        $display("PASS/FAIL summary: checks=%0d errors=%0d", checks, errors);
        if (errors == 0) $display("PASS checks=%0d errors=0", checks);
        else             $display("FAIL checks=%0d errors=%0d", checks, errors);
        $finish;
    end

    initial begin
        #400_000_000;
        $display("FAIL timeout (watchdog) checks=%0d errors=%0d", checks, errors);
        $finish;
    end

    // debugging aid only: +vcd dumps everything, +stop_ns=<n> ends the run early
    integer stop_ns;
    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("i2c.vcd");
            $dumpvars(0, tb_i2c_master);
        end
        if ($value$plusargs("stop_ns=%d", stop_ns) && (stop_ns > 0)) begin
            repeat (stop_ns / 10) @(negedge clk);
            $display("VCD-STOP checks=%0d errors=%0d", checks, errors);
            $finish;
        end
    end

endmodule
