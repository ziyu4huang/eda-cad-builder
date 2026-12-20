module axi2mem
  #(
    parameter AXI_ADDR_WIDTH = 32,
    parameter AXI_DATA_WIDTH = 64,
    parameter AXI_ID_WIDTH   = 10,
    parameter OKAY           = 2'b00
  )(
    // Clock and Reset
    input logic clk,
    input logic rst_n,

    output logic                        mem_req_o,
    output logic [AXI_ADDR_WIDTH-1:0]   mem_addr_o,
    output logic                        mem_we_o,
    output logic [3:0]                  mem_be_o,
    input  logic [31:0]                 mem_rdata_i,
    output logic [31:0]                 mem_wdata_o,

    // AXI read address channel
    input  wire                      ar_valid,
    input  wire [AXI_ADDR_WIDTH-1:0] ar_addr,
    input  wire [2:0]                ar_prot,
    input  wire [3:0]                ar_region,
    input  wire [7:0]                ar_len,
    input  wire [2:0]                ar_size,
    input  wire [1:0]                ar_burst,
    input  wire                      ar_lock,
    input  wire [3:0]                ar_cache,
    input  wire [3:0]                ar_qos,
    input  wire [AXI_ID_WIDTH-1:0]   ar_id,
    input  wire [5:0]                ar_user,
    output reg                       ar_ready,

    // AXI write address channel
    input  wire                      aw_valid,
    input  wire [AXI_ADDR_WIDTH-1:0] aw_addr,
    input  wire [2:0]                aw_prot,
    input  wire [3:0]                aw_region,
    input  wire [7:0]                aw_len,
    input  wire [2:0]                aw_size,
    input  wire [1:0]                aw_burst,
    input  wire                      aw_lock,
    input  wire [3:0]                aw_cache,
    input  wire [3:0]                aw_qos,
    input  wire [AXI_ID_WIDTH-1:0]   aw_id,
    input  wire [5:0]                aw_user,
    output reg                       aw_ready,

    // AXI write data channel
    input  wire                          w_valid,
    input  wire [AXI_DATA_WIDTH-1:0]     w_data,
    input  wire [(AXI_DATA_WIDTH/8)-1:0] w_strb,
    input  wire [5:0]                    w_user,
    input  wire                          w_last,
    output reg                           w_ready,

    // AXI read data channel
    output reg                       r_valid,
    output reg [AXI_DATA_WIDTH-1:0]  r_data,
    output reg [1:0]                 r_resp,
    output reg                       r_last,
    output reg [AXI_ID_WIDTH-1:0]    r_id,
    output reg [5:0]                 r_user,
    input  wire                      r_ready,

    // AXI write response channel
    output reg                       b_valid,
    output reg [1:0]                 b_resp,
    output reg [AXI_ID_WIDTH-1:0]    b_id,
    output reg [5:0]                 b_user,
    input  wire                      b_ready
  );

  enum logic [3:0] { IDLE, READ_WAIT, READ_L, READ_H, READ, WRITE_DATA, WRITE_L, WRITE_H, WRITE_DONE } CS, NS;
  logic   [AXI_ADDR_WIDTH-1:0]   addr, addr_q;
  logic   [AXI_ID_WIDTH-1:0]     arid, arid_q;
  logic   [AXI_ID_WIDTH-1:0]     awid, awid_q;
  logic   [AXI_DATA_WIDTH-1:0]   data_q, data;
  logic   [AXI_DATA_WIDTH/8-1:0] strobe_q, strobe;

  always_ff @(posedge clk, negedge rst_n)
  begin
    if (rst_n == 1'b0)
    begin
      CS     <= IDLE;
      addr_q <= 'h0;
      arid_q <= 'h0;
      awid_q <= 'h0;
      data_q <= 'h0;
      strobe_q <= 'h0;
    end
    else
    begin
      CS     <= NS;
      addr_q <= addr;
      arid_q <= arid;
      awid_q <= awid;
      data_q <= data;
      strobe_q <= strobe;
    end
  end

  always_comb
  begin
    NS             = CS;
    addr           = addr_q;
    awid           = awid_q;
    arid           = arid_q;

    strobe         = strobe_q;
    data           = data_q;

    ar_ready = 1'b0;
    aw_ready = 1'b0;
    r_valid  = 1'b0;
    r_id     = arid_q;
    r_resp   = OKAY;
    w_ready  = 1'b0;
    b_id     = awid_q;
    b_resp   = OKAY;
    b_valid  = 1'b0;

    mem_req_o      = 1'b0;
    mem_addr_o     = {addr_q[31:3], 3'b000};
    mem_wdata_o    = data_q[31:0];
    mem_we_o       = 1'b0;
    mem_be_o       = strobe_q[3:0];

    case (CS)
      IDLE:
      begin
        if (ar_valid)
        begin
          NS   = READ_L;
          addr = ar_addr;
          arid = ar_id;

          ar_ready = 1'b1;
        end
        else if(aw_valid)
        begin
          NS  = WRITE_DATA;
          addr = aw_addr;
          awid = aw_id;

          aw_ready = 1'b1;
        end
      end

      READ_L:
      begin
        mem_req_o  = 1'b1;
        mem_addr_o = {addr_q[31:3], 3'b000};

        NS = READ_H;
      end

      READ_H:
      begin
        mem_req_o  = 1'b1;
        mem_addr_o = {addr_q[31:3], 3'b100};
        data[31:0] = mem_rdata_i;

        NS = READ_WAIT;
      end

      READ_WAIT:
      begin
        data[63:32] = mem_rdata_i;

        NS = READ;
      end

      READ:
      begin
        r_valid = 1'b1;
        r_id    = arid_q;
        r_resp  = OKAY;

        if (r_ready)
          NS = IDLE;
      end

      WRITE_DATA:
      begin
        w_ready = 1'b1;
        strobe        = w_strb;
        data          = w_data;

        if (w_valid)
        begin
          NS = WRITE_L;
        end
      end

      WRITE_L:
      begin
        mem_we_o   = 1'b1;
        mem_req_o  = 1'b1;
        mem_be_o   = strobe_q[3:0];
        mem_addr_o = {addr_q[31:3], 3'b000};
        mem_wdata_o = data_q[31:0];

        NS = WRITE_H;
      end

      WRITE_H:
      begin
        mem_we_o   = 1'b1;
        mem_req_o  = 1'b1;
        mem_be_o   = strobe_q[7:4];
        mem_addr_o = {addr_q[31:3], 3'b100};
        mem_wdata_o = data_q[63:32];

        NS = WRITE_DONE;
      end

      WRITE_DONE:
      begin
        b_id    = awid_q;
        b_resp  = OKAY;
        b_valid = 1'b1;

        if(b_ready)
          NS = IDLE;
      end

    endcase
  end

  assign r_data = data_q;
  assign r_last = 1'b1;

endmodule
