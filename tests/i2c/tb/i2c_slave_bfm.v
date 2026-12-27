`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// i2c_slave_bfm.v — I2C slave behavioural model for the pad-split core
//
// Drives the bus with open-drain semantics like the DUT: sda_low / scl_low = 1
// pulls the line low, 0 releases it. The testbench resolves the wired-AND:
//     wire sda_pin = ~(dut_sda_oe | u_bfm.sda_low);
// Edges are detected on clk (one cycle late), which is far inside a bit time.
//
// Behaviour
//   * matches `addr`, ACKs it when ack_addr = 1, records R/W in addr_rw
//   * master writes: received data byte i of the transaction is logged in
//     rx_data[i]; rx_count is the total since reset; nack_on_rx[i] = 1 NACKs
//     data byte i (the slave keeps listening after a NACK)
//   * master reads: transmits tx_data[i] for byte i of the transaction, logs
//     the master's ACK bits in master_ack_log[i], stops after a NACK;
//     tx_count is the total number of bytes sent since reset
//   * stretch_cycles != 0 holds SCL low that long each time the slave starts
//     driving SDA (ACK bit, first bit of a transmitted byte)
// -----------------------------------------------------------------------------
module i2c_slave_bfm (
    input  wire        clk,
    input  wire        rst,
    input  wire        scl_pin,
    input  wire        sda_pin,
    output reg         sda_low,
    output reg         scl_low,
    input  wire [6:0]  addr,
    input  wire        ack_addr,
    input  wire [7:0]  nack_on_rx,
    input  wire [31:0] stretch_cycles,
    output reg  [7:0]  rx_data [0:63],
    output reg  [7:0]  rx_count,
    input  wire [7:0]  tx_data [0:63],   // loaded by the testbench before a read
    output reg  [7:0]  tx_count,
    output reg         master_ack_log [0:63],
    output reg  [31:0] start_count,
    output reg  [31:0] stop_count,
    output reg         addr_rw
);

    reg scl_d, sda_d;
    always @(posedge clk) begin
        if (rst) begin
            scl_d <= 1'b1;
            sda_d <= 1'b1;
        end else begin
            scl_d <= scl_pin;
            sda_d <= sda_pin;
        end
    end
    wire scl_rise = scl_pin & ~scl_d;
    wire scl_fall = ~scl_pin & scl_d;
    wire sda_rise = sda_pin & ~sda_d;
    wire sda_fall = ~sda_pin & sda_d;
    wire start_ev = scl_pin & sda_fall;
    wire stop_ev  = scl_pin & sda_rise;

    localparam SL_IDLE     = 0;
    localparam SL_RX       = 1;   // receiving a byte (address or data)
    localparam SL_ACK_WAIT = 2;   // byte complete, waiting for SCL to fall to drive ACK
    localparam SL_ACK      = 3;   // driving the ACK bit
    localparam SL_TX       = 4;   // transmitting a byte
    localparam SL_RXACK    = 5;   // receiving the master's ACK/NACK
    localparam SL_IGNORE   = 6;   // address NACKed: out until the next START

    reg [2:0]  st;
    reg [3:0]  bitn;
    reg [7:0]  sh;
    reg        rw_q;             // R/W bit of the address byte (last bit sampled)
    reg [5:0]  tx_i;             // byte index within the current transaction
    reg [5:0]  rx_i;
    reg        is_addr;
    reg        skip_fall;        // the SCL fall that belongs to the START is not a bit boundary
    reg        do_ack;
    reg        master_ack;
    reg [31:0] stretch_cnt;

    wire [5:0]  tx_next_i = tx_i + 6'd1;
    wire [7:0]  tx_cur    = tx_data[tx_i];
    wire [7:0]  tx_next   = tx_data[tx_next_i];
    wire [7:0]  rx_byte   = {sh[6:0], sda_pin};
    wire        nack_this = nack_on_rx[rx_i[2:0]];

    // protocol sequencer
    always @(posedge clk) begin
        if (rst) begin
            st          <= SL_IDLE;
            sda_low     <= 1'b0;
            scl_low     <= 1'b0;
            bitn        <= 4'd0;
            sh          <= 8'd0;
            rw_q        <= 1'b0;
            tx_i        <= 6'd0;
            is_addr     <= 1'b1;
            skip_fall   <= 1'b0;
            master_ack  <= 1'b0;
            stretch_cnt <= 32'd0;
            tx_count    <= 8'd0;
            start_count <= 32'd0;
            stop_count  <= 32'd0;
            addr_rw     <= 1'b0;
        end else begin
            // SCL stretcher
            if (stretch_cnt != 32'd0) begin
                stretch_cnt <= stretch_cnt - 32'd1;
                scl_low     <= 1'b1;
            end else begin
                scl_low <= 1'b0;
            end

            if (start_ev) begin
                start_count <= start_count + 32'd1;
                st          <= SL_RX;
                bitn        <= 4'd0;
                sh          <= 8'd0;
                tx_i        <= 6'd0;
                is_addr     <= 1'b1;
                skip_fall   <= 1'b1;
                sda_low     <= 1'b0;
            end else if (stop_ev) begin
                stop_count <= stop_count + 32'd1;
                st         <= SL_IDLE;
                sda_low    <= 1'b0;
                bitn       <= 4'd0;
            end else begin
                case (st)
                    SL_RX: begin
                        if (scl_rise) begin
                            sh <= {sh[6:0], sda_pin};
                            if (bitn == 4'd7) begin
                                rw_q   <= sda_pin;
                                st     <= SL_ACK_WAIT;
                            end
                        end else if (scl_fall) begin
                            if (skip_fall) begin
                                skip_fall <= 1'b0;            // START condition: SCL falls, no bit ended
                            end else begin
                                bitn <= bitn + 4'd1;
                            end
                        end
                    end
                    SL_ACK_WAIT: begin
                        if (scl_fall) begin                 // ACK bit starts: drive it
                            sda_low <= do_ack;
                            bitn    <= 4'd0;
                            if (stretch_cycles != 32'd0) begin
                                stretch_cnt <= stretch_cycles;
                            end
                            st <= SL_ACK;
                        end
                    end
                    SL_ACK: begin
                        if (scl_fall) begin                 // end of the ACK bit
                            sda_low <= 1'b0;
                            if (is_addr) begin
                                is_addr <= 1'b0;
                                addr_rw  <= rw_q;
                                if (do_ack & rw_q) begin        // read: first data bit goes out now
                                    st      <= SL_TX;
                                    bitn    <= 4'd0;
                                    sh      <= tx_cur;
                                    sda_low <= ~tx_cur[7];
                                end else if (do_ack) begin
                                    st <= SL_RX;             // write data follows
                                end else begin
                                    st <= SL_IGNORE;         // not addressed
                                end
                            end else begin
                                st <= SL_RX;                 // next data byte
                            end
                        end
                    end
                    SL_TX: begin
                        if (scl_fall) begin
                            if (bitn == 4'd7) begin
                                sda_low <= 1'b0;
                                st      <= SL_RXACK;
                            end else begin
                                bitn    <= bitn + 4'd1;
                                sda_low <= ~sh[3'd6 - bitn[2:0]];
                            end
                        end
                    end
                    SL_RXACK: begin
                        if (scl_rise) begin
                            master_ack <= ~sda_pin;
                        end
                        if (scl_fall) begin
                            master_ack_log[tx_i] <= master_ack;
                            tx_count <= tx_count + 8'd1;     // counts bytes sent, NACKed or not
                            if (master_ack) begin
                                st       <= SL_TX;
                                bitn     <= 4'd0;
                                tx_i     <= tx_next_i;
                                sh       <= tx_next;
                                sda_low  <= ~tx_next[7];
                                if (stretch_cycles != 32'd0) begin
                                    stretch_cnt <= stretch_cycles;
                                end
                            end else begin
                                st <= SL_IDLE;               // master NACKed: wait for STOP / START
                            end
                        end
                    end
                    default: begin                          // SL_IDLE, SL_IGNORE
                        sda_low <= 1'b0;
                    end
                endcase
            end
        end
    end

    // The ACK decision and the receive log happen when a byte completes.
    always @(posedge clk) begin
        if (rst) begin
            do_ack   <= 1'b0;
            rx_count <= 8'd0;
            rx_i     <= 6'd0;
        end else if (start_ev) begin
            rx_i <= 6'd0;
        end else if ((st == SL_RX) && scl_rise && (bitn == 4'd7)) begin
            if (is_addr) begin
                do_ack <= ack_addr & (rx_byte[7:1] == addr);
            end else begin
                do_ack       <= ~nack_this;
                rx_data[rx_i] <= rx_byte;
                rx_i         <= rx_i + 6'd1;
                rx_count     <= rx_count + 8'd1;
            end
        end
    end

endmodule
