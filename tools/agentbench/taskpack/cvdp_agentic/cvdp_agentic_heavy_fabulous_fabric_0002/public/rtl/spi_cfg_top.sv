// SPDX-FileCopyrightText: © 2025 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

/*
Top-level module that instantiates the SPI controller and fabric configuration modules.
This module connects the SPI controller output to the fabric configuration input
to create a complete bitstream loading and configuration system.
*/

module spi_cfg_top #(
    // SPI Controller parameters
    parameter BITSTREAM_LENGTH_WORDS = 100,
    parameter SLOT_OFFSET_WORDS = 128,
    parameter NUM_SLOTS = 16,
    
    // Fabric Config parameters
    parameter FrameBitsPerRow = 32,
    parameter MaxFramesPerCol = 20,
    parameter FrameSelectWidth = 5,
    parameter NumColumns = 12,
    parameter NumRows = 18
)(
    // Clock and reset
    input  logic  clk_i,
    input  logic  rst_ni,
    
    // SPI controller control inputs
    input  logic  start_i,
    input  logic  [$clog2(NUM_SLOTS)-1:0] slot_i,
    
    // SPI interface
    output logic  sclk_o,
    output logic  cs_no,
    output logic  mosi_o,
    input  logic  miso_i,
    
    // Status outputs
    output logic  spi_busy_o,
    output logic  config_busy_o,
    output logic  configured_o,
    
    // Fabric outputs
    output logic [(FrameBitsPerRow*NumRows)-1:0]    FrameData_o,
    output logic [(MaxFramesPerCol*NumColumns)-1:0] FrameStrobe_o
);

    // Internal signals connecting SPI controller to fabric config
    logic [31:0] bitstream_data;
    logic        bitstream_valid;

    // Instantiate SPI controller
    fabric_spi_controller #(
        .BITSTREAM_LENGTH_WORDS(BITSTREAM_LENGTH_WORDS),
        .SLOT_OFFSET_WORDS(SLOT_OFFSET_WORDS),
        .NUM_SLOTS(NUM_SLOTS)
    ) u_spi_controller (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .start_i(start_i),
        .slot_i(slot_i),
        .bitstream_data_o(bitstream_data),
        .bitstream_valid_o(bitstream_valid),
        .busy_o(spi_busy_o),
        .sclk_o(sclk_o),
        .cs_no(cs_no),
        .mosi_o(mosi_o),
        .miso_i(miso_i)
    );

    // Instantiate fabric configuration module
    fabric_config #(
        .FrameBitsPerRow(FrameBitsPerRow),
        .MaxFramesPerCol(MaxFramesPerCol),
        .FrameSelectWidth(FrameSelectWidth),
        .NumColumns(NumColumns),
        .NumRows(NumRows)
    ) u_fabric_config (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .bitstream_data_i(bitstream_data),
        .bitstream_valid_i(bitstream_valid),
        .busy_o(config_busy_o),
        .configured_o(configured_o),
        .FrameData_o(FrameData_o),
        .FrameStrobe_o(FrameStrobe_o)
    );

endmodule
