`timescale 1ns / 1ps

module eth_demux #
(
    parameter M_COUNT = 4,
    parameter DATA_WIDTH = 8,
    parameter KEEP_ENABLE = (DATA_WIDTH > 8),
    parameter KEEP_WIDTH = (DATA_WIDTH / 8),
    parameter ID_ENABLE = 0,
    parameter ID_WIDTH = 8,
    parameter DEST_ENABLE = 0,
    parameter DEST_WIDTH = 8,
    parameter USER_ENABLE = 1,
    parameter USER_WIDTH = 1
)
(
    input  wire                          clk,
    input  wire                          rst,

    // Ethernet frame input
    input  wire                          s_eth_hdr_valid,
    output wire                          s_eth_hdr_ready,
    input  wire [47:0]                   s_eth_dest_mac,
    input  wire [47:0]                   s_eth_src_mac,
    input  wire [15:0]                   s_eth_type,
    input  wire [DATA_WIDTH-1:0]         s_eth_payload_axis_tdata,
    input  wire [KEEP_WIDTH-1:0]         s_eth_payload_axis_tkeep,
    input  wire                          s_eth_payload_axis_tvalid,
    output wire                          s_eth_payload_axis_tready,
    input  wire                          s_eth_payload_axis_tlast,
    input  wire [ID_WIDTH-1:0]           s_eth_payload_axis_tid,
    input  wire [DEST_WIDTH-1:0]         s_eth_payload_axis_tdest,
    input  wire [USER_WIDTH-1:0]         s_eth_payload_axis_tuser,

    // Ethernet frame outputs
    output wire [M_COUNT-1:0]            m_eth_hdr_valid,
    input  wire [M_COUNT-1:0]            m_eth_hdr_ready,
    output wire [M_COUNT*48-1:0]         m_eth_dest_mac,
    output wire [M_COUNT*48-1:0]         m_eth_src_mac,
    output wire [M_COUNT*16-1:0]         m_eth_type,
    output wire [M_COUNT*DATA_WIDTH-1:0] m_eth_payload_axis_tdata,
    output wire [M_COUNT*KEEP_WIDTH-1:0] m_eth_payload_axis_tkeep,
    output wire [M_COUNT-1:0]            m_eth_payload_axis_tvalid,
    input  wire [M_COUNT-1:0]            m_eth_payload_axis_tready,
    output wire [M_COUNT-1:0]            m_eth_payload_axis_tlast,
    output wire [M_COUNT*ID_WIDTH-1:0]   m_eth_payload_axis_tid,
    output wire [M_COUNT*DEST_WIDTH-1:0] m_eth_payload_axis_tdest,
    output wire [M_COUNT*USER_WIDTH-1:0] m_eth_payload_axis_tuser,

    // Control
    input  wire                          enable,
    input  wire                          drop,
    input  wire [$clog2(M_COUNT)-1:0]    select
);

// ====================================================================
// Internal state
// ====================================================================
reg frame_active = 0;
wire [DATA_WIDTH-1:0] zero_data = {DATA_WIDTH{1'b0}};
reg [M_COUNT-1:0] active_port;

assign s_eth_hdr_ready = enable && !frame_active;
assign s_eth_payload_axis_tready = enable && frame_active;

// ====================================================================
// Header capture 
// ====================================================================
always @(posedge clk or posedge rst) begin
    if (rst) begin
        frame_active <= 0;
        active_port <= 0;
    end else begin
        if (s_eth_hdr_valid && s_eth_hdr_ready) begin
            frame_active <= 1;
            active_port <= 1 << 0;
        end

        if (s_eth_payload_axis_tvalid && s_eth_payload_axis_tready && s_eth_payload_axis_tlast) begin
            frame_active <= 0;
        end
    end
end

// ====================================================================
// Output generation
// ====================================================================
generate
    genvar i;
    for (i = 0; i < M_COUNT; i = i + 1) begin : port_output
        assign m_eth_hdr_valid[i] = active_port[i] & s_eth_hdr_valid & enable & !drop;
        assign m_eth_dest_mac[i*48 +: 48] = s_eth_dest_mac;
        assign m_eth_src_mac[i*48 +: 48] = s_eth_src_mac;
        assign m_eth_type[i*16 +: 16] = s_eth_type;

        assign m_eth_payload_axis_tvalid[i] = active_port[i] & s_eth_payload_axis_tvalid & enable & !drop;
        assign m_eth_payload_axis_tdata[i*DATA_WIDTH +: DATA_WIDTH] = zero_data; 
        assign m_eth_payload_axis_tkeep[i*KEEP_WIDTH +: KEEP_WIDTH] = s_eth_payload_axis_tkeep;
        assign m_eth_payload_axis_tlast[i] = 1'b0; 
        assign m_eth_payload_axis_tid[i*ID_WIDTH +: ID_WIDTH] = {ID_WIDTH{1'b0}};
        assign m_eth_payload_axis_tdest[i*DEST_WIDTH +: DEST_WIDTH] = {DEST_WIDTH{1'b0}};
        assign m_eth_payload_axis_tuser[i*USER_WIDTH +: USER_WIDTH] = s_eth_payload_axis_tuser;
    end
endgenerate

endmodule
