module router_register (
    input        clock,
    input        resetn,
    input        pkt_valid,
    input  [7:0] data_in,
    input        fifo_full,
    input        detect_add,
    input        lfd_state,
    input        ld_state,
    input        laf_state,
    input        full_state,
    input        rst_int_reg,
    output reg [7:0] dout,
    output reg       low_packet_valid,
    output reg       parity_done,
    output reg       err
);

reg [7:0] header ;
reg [7:0] full_state_byte ;
reg [7:0] internal_parity;
reg [7:0] packet_parity;

always @(posedge clock) begin
  if (!resetn) begin
    dout = 8'h00;
  end else begin
    if (detect_add) begin
      dout = data_in;
    end else if (lfd_state) begin
      dout = header;
    end else if (ld_state) begin
      if (fifo_full) begin
        dout = data_in;
      end else begin
        dout = data_in;
      end
    end else begin
      dout = dout;
    end
  end
end

always @(posedge clock) begin
  if (!resetn)
    full_state_byte <= 8'h00;
  else if (fifo_full)
    full_state_byte <= data_in;
end

always @(posedge clock) begin
  if (!resetn)
    header <= 8'h00;
  else if (detect_add)
    header <= data_in;
end

always @(posedge clock) begin
  if (!resetn)
    internal_parity <= 8'h00;
  else if (lfd_state)
    internal_parity <= internal_parity + header;
  else if (ld_state && pkt_valid && !full_state)
    internal_parity <= internal_parity + data_in;
end

always @(posedge clock) begin
  if (!resetn)
    packet_parity <= 8'h00;
  else if (ld_state && !pkt_valid && fifo_full)
    packet_parity <= data_in;
end

always @(posedge clock) begin
  if (!resetn)
    low_packet_valid <= 1'b0;
  else if (ld_state && !pkt_valid)
    low_packet_valid <= 1'b1;
end

always @(posedge clock) begin
  if (!resetn)
    parity_done <= 1'b0;
  else if ((ld_state && !pkt_valid && !fifo_full))
    parity_done <= 1'b1;
  else if (detect_add)
    parity_done <= 1'b0;
end

always @(posedge clock) begin
  if (!resetn)
    err <= 1'b0;
  else if (parity_done) begin
    if (internal_parity == packet_parity)
      err <= 1'b1;
    else
      err <= 1'b0;
  end
end

endmodule
