module core2axi
  #(
    parameter AXI_ADDR_WIDTH = 32,
    parameter AXI_DATA_WIDTH = 64,
    parameter AXI_ID_WIDTH   = 1,
    parameter AXI_USER_WIDTH = 6
  )(
    // Clock and Reset
    input logic clk,
    input logic rst_n,

    input  logic                    data_req_i,
    output logic                    data_gnt_o,
    output logic                    data_rvalid_o,
    input  logic [AXI_ADDR_WIDTH-1:0]   data_addr_i,
    input  logic                    data_we_i,
    input  logic [3:0]              data_be_i,
    output logic [31:0]             data_rdata_o,
    input  logic [31:0]             data_wdata_i,

    // AXI Write Address
    output logic                      aw_valid,
    input  logic                      aw_ready,
    output logic [AXI_ADDR_WIDTH-1:0] aw_addr,
    output logic [2:0]                aw_prot,
    output logic [3:0]                aw_region,
    output logic [7:0]                aw_len,
    output logic [2:0]                aw_size,
    output logic [1:0]                aw_burst,
    output logic                      aw_lock,
    output logic [3:0]                aw_cache,
    output logic [3:0]                aw_qos,
    output logic [AXI_ID_WIDTH-1:0]   aw_id,
    output logic [AXI_USER_WIDTH-1:0] aw_user,

    // AXI Read Address
    output logic                      ar_valid,
    input  logic                      ar_ready,
    output logic [AXI_ADDR_WIDTH-1:0] ar_addr,
    output logic [2:0]                ar_prot,
    output logic [3:0]                ar_region,
    output logic [7:0]                ar_len,
    output logic [2:0]                ar_size,
    output logic [1:0]                ar_burst,
    output logic                      ar_lock,
    output logic [3:0]                ar_cache,
    output logic [3:0]                ar_qos,
    output logic [AXI_ID_WIDTH-1:0]   ar_id,
    output logic [AXI_USER_WIDTH-1:0] ar_user,

    // AXI Write Data
    output logic                          w_valid,
    input  logic                          w_ready,
    output logic [AXI_DATA_WIDTH-1:0]     w_data,
    output logic [(AXI_DATA_WIDTH/8)-1:0] w_strb,
    output logic                          w_last,
    output logic [AXI_USER_WIDTH-1:0]     w_user,

    // AXI Read Data
    input  logic                      r_valid,
    output logic                      r_ready,
    input  logic [AXI_DATA_WIDTH-1:0] r_data,
    input  logic [1:0]                r_resp,
    input  logic                      r_last,
    input  logic [AXI_ID_WIDTH-1:0]   r_id,
    input  logic [AXI_USER_WIDTH-1:0] r_user,

    // AXI Write Response
    input  logic                      b_valid,
    output logic                      b_ready,
    input  logic [1:0]                b_resp,
    input  logic [AXI_ID_WIDTH-1:0]   b_id,
    input  logic [AXI_USER_WIDTH-1:0] b_user
  );


  enum logic [2:0] { IDLE, READ_WAIT, READ_ACK, WRITE_DATA, WRITE_WAIT } CS, NS;

  logic    gnt_q;

  logic    id, id_q;
  logic    done;

  logic    highlow_q;

  always_ff @(posedge clk, negedge rst_n)
  begin
    if (rst_n == 1'b0)
    begin
      CS        <= IDLE;
      gnt_q     <= 1'b0;
      id_q      <= 'h0;
      highlow_q <= 1'b0;
    end
    else
    begin
      CS        <= NS;
      gnt_q     <= data_gnt_o;
      id_q      <= id;
      highlow_q <= data_addr_i[2];
    end
  end

  always_comb
  begin
    NS = CS;
    done = 1'b0;

    data_gnt_o = 1'b0;

    aw_valid = 1'b0;
    ar_valid = 1'b0;
    r_ready  = 1'b0;
    w_valid  = 1'b0;
    b_ready  = 1'b0;

    case (CS)
      IDLE:
      begin
        if (data_req_i)
        begin

          if (data_we_i)
          begin
            aw_valid = 1'b1;

            if (aw_ready)
              NS = WRITE_DATA;
          end
          else
          begin
            ar_valid = 1'b1;

            if (ar_ready)
              NS = READ_WAIT;
          end
        end
      end

      WRITE_DATA:
      begin
        w_valid = 1'b1;

        if (w_ready)
        begin
          NS = WRITE_WAIT;
          data_gnt_o = 1'b1;
        end
      end

      WRITE_WAIT:
      begin
        b_ready = 1'b1;

        if (b_valid)
        begin
          done = 1'b1;
          NS = IDLE;
        end
      end

      READ_WAIT:
      begin
        if (r_valid)
        begin
          data_gnt_o = 1'b1;
          NS = READ_ACK;
        end
      end

      READ_ACK:
      begin
        done = 1'b1;
        r_ready = 1'b1;
        NS = IDLE;
      end
    endcase
  end

  assign aw_id     = id;
  assign aw_addr   = data_addr_i;
  assign aw_size   = 'h0;
  assign aw_len    = 'h0;
  assign aw_burst  = 'h0;
  assign aw_prot   = 'h0;
  assign aw_region = 'h0;
  assign aw_lock   = 'h0;
  assign aw_cache  = 'h0;
  assign aw_qos    = 'h0;
  assign aw_user   = 'h0;

  assign ar_id     = id;
  assign ar_addr   = data_addr_i;
  assign ar_size   = 3'b010;
  assign ar_len    = 4'b0000;
  assign ar_burst  = 2'b01;
  assign ar_prot   = 'h0;
  assign ar_region = 'h0;
  assign ar_lock   = 'h0;
  assign ar_cache  = 'h0;
  assign ar_qos    = 'h0;
  assign ar_user   = 'h0;

  assign w_last  = 'h1;
  assign w_user  = 'h0;
  assign w_strb  = data_be_i;
  assign w_data  = {data_wdata_i, data_wdata_i};

  assign data_rdata_o   = (highlow_q == 1'b1) ? r_data[63:32] : r_data[31:0];

  assign data_rvalid_o  = gnt_q;


  assign id = (done) ? (~id_q) : id_q;

endmodule
