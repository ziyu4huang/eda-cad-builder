`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// props_wrapper.v — formal properties around i2c_master (sv or xls shell + kernel)
//
// Assertions live here, never in the RTL. All properties are stated on the
// core's own registered drive (scl_oe / sda_oe = drive low) and its FSM, with
// open-drain semantics: "SCL is low" means the master drives it.
//
// The wrapper instantiates the kernel (i2c_next: the sv kernel, or the xls one —
// same module name) and reproduces the shell's single register
// (state <= next_state, rtl/i2c_master.v); yosys cannot read hierarchical
// references such as dut.state (it silently turns them into undef), so the
// state vector has to live in this module.
//
//   P1  SDA only changes while the master drives SCL low — or it *is* the START
//       (sda_oe rising in S_START_A) / STOP (sda_oe falling in S_STOP_C)
//   P2  the bus is released whenever the engine is idle
//   P3  EN = 0 forces the engine idle (one cycle later, no flags)
//   P4  SCL is driven exactly in the low phases and released in the high phases
//   P5  phase timers never run past their target (DIVIDER is frozen while BUSY)
//   P6  a START is only issued when both lines read high
//   P7  HOLD releases SDA after one hold cycle
//   P8  DIVIDER cannot change while BUSY
// -----------------------------------------------------------------------------
module props_wrapper (
    input wire        clk,
    input wire        rst,
    input wire [7:0]  paddr,
    input wire [31:0] pwdata,
    input wire        psel,
    input wire        penable,
    input wire        pwrite,
    input wire        scl_i,
    input wire        sda_i
);
    wire [31:0] prdata;
    wire        pready, pslverr, scl_oe, sda_oe, irq;

    localparam W_STATE = 139;
    reg  [W_STATE-1:0] state;
    wire [W_STATE-1:0] next_state;

    i2c_next u_next (
        .rst(rst), .state(state),
        .scl_i(scl_i), .sda_i(sda_i),
        .paddr(paddr), .pwdata(pwdata), .psel(psel), .penable(penable), .pwrite(pwrite),
        .next_state(next_state), .prdata(prdata), .pready(pready), .pslverr(pslverr),
        .scl_oe(scl_oe), .sda_oe(sda_oe), .irq(irq)
    );

    always @(posedge clk) state <= next_state;

    // state fields (layout: i2c_next.v)
    wire [3:0]  fsm      = state[101 +: 4];
    wire        busy     = state[57];
    wire        en       = state[0];
    wire [15:0] tick     = state[119 +: 16];
    wire [15:0] div_low  = state[4 +: 16];
    wire [15:0] div_high = state[20 +: 16];
    wire [15:0] eff_div_low = (div_low < 16'd2) ? 16'd2 : div_low;   // engine's minimum low phase
    wire        sda_sync = state[136];
    wire        scl_sync = state[138];
    localparam [3:0] S_IDLE = 4'd0, S_START_A = 4'd1, S_RSTART_A = 4'd3, S_RSTART_B = 4'd4,
                      S_BIT_LOW = 4'd5, S_BIT_RISE = 4'd6, S_BIT_HIGH = 4'd7, S_HOLD = 4'd8,
                      S_STOP_A = 4'd9, S_STOP_B = 4'd10, S_STOP_C = 4'd11;

    // the proof starts from a reset cycle (otherwise the flops start unconstrained)
    reg f_init = 1'b1;
    always @(posedge clk) f_init <= 1'b0;
    always @(posedge clk) if (f_init) assume(rst);

    reg past_valid = 1'b0;
    always @(posedge clk) past_valid <= !rst;

    // Properties are written as implications inside the assert, with only
    // past_valid as the enable (no $past() in an if-enable).
    always @(posedge clk) begin
        if (past_valid) begin
            // P1
            assert(!(sda_oe != $past(sda_oe)) || !$past(en) || scl_oe
                   || (sda_oe && (fsm == S_START_A)) || (!sda_oe && (fsm == S_STOP_C)));
            // P2
            assert((fsm != S_IDLE) || (!scl_oe && !sda_oe));
            // P3
            assert($past(en) || ((fsm == S_IDLE) && !busy));
            // P4
            assert((fsm != S_BIT_LOW && fsm != S_HOLD && fsm != S_STOP_A && fsm != S_RSTART_A) || scl_oe);
            assert((fsm != S_START_A && fsm != S_BIT_RISE && fsm != S_BIT_HIGH && fsm != S_RSTART_B
                    && fsm != S_STOP_B && fsm != S_STOP_C) || !scl_oe);
            // P5
            assert((fsm != S_BIT_HIGH && fsm != S_STOP_B) || (tick <= div_high));
            assert((fsm != S_BIT_LOW && fsm != S_START_A && fsm != S_STOP_A && fsm != S_RSTART_A
                    && fsm != S_STOP_C && fsm != S_RSTART_B) || (tick <= eff_div_low));
            // P6
            assert(!($past(fsm == S_IDLE) && (fsm == S_START_A))
                   || ($past(busy) && $past(sda_sync) && $past(scl_sync)));
            // P7
            assert(!($past(fsm == S_HOLD) && (fsm == S_HOLD)) || !sda_oe);
            // P8
            assert(!$past(busy) || ($stable(div_low) && $stable(div_high)));
        end
    end
endmodule
