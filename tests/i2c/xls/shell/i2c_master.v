`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// i2c_master.v — I2C master controller top level (xls variant): register shell
//
// Same ports as rtl/i2c_master.v (sv variant), so every testbench, the formal
// properties and the ORFS configuration take either file list unchanged. The
// kernel is the XLS-generated i2c_next (xls/gen.sh from xls/spec/i2c_next.x):
// one packed output out[175:0] = {next_state[138:0], prdata[31:0], pready,
// pslverr, scl_oe, sda_oe, irq} — first tuple element in the most significant
// position (combinational codegen convention). Reset lives inside the kernel.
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
    wire [175:0]       out;

    i2c_next u_next (
        .rst     (rst),
        .state   (state),
        .scl_i   (scl_i),
        .sda_i   (sda_i),
        .paddr   (paddr),
        .pwdata  (pwdata),
        .psel    (psel),
        .penable (penable),
        .pwrite  (pwrite),
        .out     (out)
    );

    wire [W_STATE-1:0] next_state = out[175:37];

    assign prdata   = out[36:5];
    assign pready   = out[4];
    assign pslverr  = out[3];
    assign scl_oe   = out[2];
    assign sda_oe   = out[1];
    assign irq      = out[0];

    always @(posedge clk) begin
        state <= next_state;
    end

endmodule
