`default_nettype none

module top_fabric_spi_config #(
    parameter FrameBitsPerRow = 32,
    parameter MaxFramesPerCol = 20,
    parameter FrameSelectWidth = 5,
    parameter NumColumns = 12,
    parameter NumRows = 18
)(
    input  logic clk_i,
    input  logic rst_ni,

    // SPI interface
    input  logic sclk_i,
    input  logic cs_ni,
    input  logic mosi_i,
    output logic miso_o,

    // Fabric outputs
    output logic [(FrameBitsPerRow*NumRows)-1:0]    FrameData_o,
    output logic [(MaxFramesPerCol*NumColumns)-1:0] FrameStrobe_o,

    // Status outputs
    output logic busy_o,
    output logic configured_o
);

    // Internal signals connecting SPI receiver to fabric config
    logic [31:0] bitstream_data;
    logic        bitstream_valid;

    // Instantiate SPI receiver
    fabric_spi_receiver u_spi_receiver (
        .clk_i(clk_i),
        .rst_ni(rst_ni),
        .bitstream_data_o(bitstream_data),
        .bitstream_valid_o(bitstream_valid),
        .enable_i(1'b1),  // Always enabled for this dummy top
        .sclk_i(sclk_i),
        .cs_ni(cs_ni),
        .mosi_i(mosi_i),
        .miso_o(miso_o)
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
        .busy_o(busy_o),
        .configured_o(configured_o),
        .FrameData_o(FrameData_o),
        .FrameStrobe_o(FrameStrobe_o)
    );

endmodule
