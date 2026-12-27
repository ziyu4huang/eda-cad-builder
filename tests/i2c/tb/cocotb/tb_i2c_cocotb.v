`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// tb_i2c_cocotb.v — cocotb top for the I2C master (pad-split core)
//
// Instantiates the DUT and resolves the wired-AND bus in the testbench:
//     scl_pin = ~(dut.scl_oe | py_scl_low)      sda_pin = ~(dut.sda_oe | py_sda_low)
// py_sda_low / py_scl_low are driven by the Python slave model (open-drain:
// 1 = pull low, 0 = release). Everything else (APB, checks) lives in Python:
// i2c_bus.py (pin monitor + slave model), test_i2c_master.py (tests T1-T12).
// -----------------------------------------------------------------------------
module tb_i2c_cocotb (
    input  wire        clk,
    input  wire        rst,
    input  wire [7:0]  paddr,
    input  wire [31:0] pwdata,
    input  wire        psel,
    input  wire        penable,
    input  wire        pwrite,
    output wire [31:0] prdata,
    output wire        pready,
    output wire        pslverr,
    input  wire        py_scl_low,
    input  wire        py_sda_low,
    output wire        irq
);

    wire        scl_oe;
    wire        sda_oe;
    wire        scl_pin = ~(scl_oe | py_scl_low);
    wire        sda_pin = ~(sda_oe | py_sda_low);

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

endmodule
