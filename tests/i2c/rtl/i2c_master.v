`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// i2c_master.v — I2C master controller top level (sv variant): register shell
//
// The whole design is one state register plus the combinational kernel
// rtl/i2c_next.v (state layout and behaviour: tests/i2c/README.md §6, and
// the header of i2c_next.v). Ports are identical to the xls variant
// (xls/shell/i2c_master.v) so every testbench, the formal properties and the
// ORFS configuration can take either file list unchanged.
// -----------------------------------------------------------------------------
module i2c_master (
    input  wire        clk,
    input  wire        rst,          // synchronous, active high
    // APB3 slave, zero wait state
    input  wire [7:0]  paddr,
    input  wire [31:0] pwdata,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    output wire [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    // I2C bus, pad split: 1 = drive low, 0 = release
    input  wire        scl_i,
    output wire        scl_oe,
    input  wire        sda_i,
    output wire        sda_oe,
    // interrupt
    output wire        irq
);

    localparam W_STATE = 139;

    reg  [W_STATE-1:0] state;
    wire [W_STATE-1:0] next_state;

    i2c_next u_next (
        .rst        (rst),
        .state      (state),
        .scl_i      (scl_i),
        .sda_i      (sda_i),
        .paddr      (paddr),
        .pwdata     (pwdata),
        .psel       (psel),
        .penable    (penable),
        .pwrite     (pwrite),
        .next_state (next_state),
        .prdata     (prdata),
        .pready     (pready),
        .pslverr    (pslverr),
        .scl_oe     (scl_oe),
        .sda_oe     (sda_oe),
        .irq        (irq)
    );

    always @(posedge clk) begin
        state <= next_state;
    end

endmodule
