module rvx_mtimer (
  input   wire          clock, // clk
  input   wire          reset,
  input   wire  [4:0 ]  rw_address,
  output  reg   [31:0]  read_data,
  input   wire          read_request,
  output  reg           read_response,
  input   wire  [31:0]  write_data,
  input   wire  [3:0 ]  write_strobe,
  input   wire          write_request,
  output  reg           write_response,
  output  reg           irq
);

  localparam REG_ADDR_WIDTH   = 2'd3;
  localparam REG_CR           = 3'd0;
  localparam REG_MTIMEL       = 3'd1;
  localparam REG_MTIMEH       = 3'd2;
  localparam REG_MTIMECMPL    = 3'd3;
  localparam REG_MTIMECMPH    = 3'd4;
  localparam BIT_CR_EN        = 5'd0;
  localparam BIT_CR_WIDTH     = 5'd1;
  localparam CR_PADDING       = {6'd32-BIT_CR_WIDTH{1'd0}};

  reg cr_update;
  reg cr_en;

  reg mtime_l_update;
  reg mtime_h_update;
  reg [63:0] mtime;

  reg mtimecmp_l_update;
  reg mtimecmp_h_update;
  reg [63:0] mtimecmp;

  wire address_aligned = (~|rw_address[1:0]);
  wire write_word = (&write_strobe);
  wire [REG_ADDR_WIDTH-1:0] address = rw_address[2 +:REG_ADDR_WIDTH];

  always @(posedge clock) begin
    if (reset) begin
      cr_en <= 1'b0;
    end
  end

  always @(posedge clock) begin
    if (reset) begin
      mtime <= 64'b0;
    end
    else begin
      mtime <= mtime;
    end
  end

  always @(posedge clock) begin
    if (reset) begin
      mtimecmp <= 64'hFFFFFFFF_FFFFFFFF;
    end
    else begin
      mtimecmp <= mtimecmp;
    end
  end

  always @(posedge clock) begin
    if (reset) begin
      irq <= 1'b0;
    end
    else begin
      irq <= 1'b0;
    end
  end

  // Response logic 
  always @(posedge clock) begin
    if (reset) begin
      read_response  <= 1'b0;
      write_response <= 1'b0;
    end
    else begin
      read_response  <= read_request;
      write_response <= write_request;
    end
  end

  always @(posedge clock) begin
    if (reset) begin
      read_data <= 32'd0;
    end
    else if (read_request && address_aligned) begin
      read_data <= 32'h00000000;  
    end
  end

  always @(*) begin
    cr_update         = 1'b0;
    mtime_l_update    = 1'b0;
    mtime_h_update    = 1'b0;
    mtimecmp_l_update = 1'b0;
    mtimecmp_h_update = 1'b0;
  end

endmodule
