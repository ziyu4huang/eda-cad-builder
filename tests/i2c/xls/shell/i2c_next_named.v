`timescale 1ns/1ps
// i2c_next_named.v — named-port adapter around the XLS-generated kernel
//
// The combinational generator emits one packed output out[175:0]; this adapter
// gives the kernel the same named ports as rtl/i2c_next.v so that consumers
// which instantiate `i2c_next` by name (formal/props_wrapper.v) can take either
// kernel. Generated kernel module name for this adapter: i2c_next_xls.
module i2c_next (
    input  wire         rst,
    input  wire [138:0] state,
    input  wire         scl_i,
    input  wire         sda_i,
    input  wire [7:0]   paddr,
    input  wire [31:0]  pwdata,
    input  wire         psel,
    input  wire         penable,
    input  wire         pwrite,
    output wire [138:0] next_state,
    output wire [31:0]  prdata,
    output wire         pready,
    output wire         pslverr,
    output wire         scl_oe,
    output wire         sda_oe,
    output wire         irq
);
    wire [175:0] out;
    i2c_next_xls u_kernel (
        .rst(rst), .state(state), .scl_i(scl_i), .sda_i(sda_i),
        .paddr(paddr), .pwdata(pwdata), .psel(psel), .penable(penable), .pwrite(pwrite),
        .out(out)
    );
    assign next_state = out[175:37];
    assign prdata     = out[36:5];
    assign pready     = out[4];
    assign pslverr    = out[3];
    assign scl_oe     = out[2];
    assign sda_oe     = out[1];
    assign irq        = out[0];
endmodule
