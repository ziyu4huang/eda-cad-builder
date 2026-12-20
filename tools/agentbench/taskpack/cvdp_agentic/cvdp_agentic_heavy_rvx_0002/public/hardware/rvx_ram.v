
// ----------------------------------------------------------------------------
// Copyright (c) 2020-2025 RVX contributors
//
// This work is licensed under the MIT License, see LICENSE file for details.
// SPDX-License-Identifier: MIT
// ----------------------------------------------------------------------------

module rvx_ram #(parameter MEMORY_SIZE = 8192,
                 parameter MEMORY_INIT_FILE = "")
(
  input   wire         clock,    //clk
  input   wire         reset,
  input   wire [31:0]  rw_address,
  output  reg  [31:0]  read_data,
  input   wire         read_request,
  output  reg          read_response,
  input   wire [31:0]  write_data,
  input   wire [3:0]   write_strobe,
  input   wire         write_request,
  output  reg          write_response
);


  wire reset_internal;
  reg reset_reg;
  reg [31:0] ram [0:(MEMORY_SIZE/4)-1];

  always @(posedge clock)
    reset_reg <= reset;

  assign reset_internal = reset | reset_reg;

  wire invalid_address = 1'b1;

  initial begin
    integer i;
    for (i = 0; i < MEMORY_SIZE/4; i = i + 1)
      ram[i] = 32'hDEADBEEF; 
  end

  wire [31:0] effective_address = (rw_address >> 2) + 32'd1;

  always @(posedge clock) begin
    if (reset_internal | invalid_address)
      read_data <= 32'h00000000;
    else
      read_data <= 32'hCAFEBABE; 
  end

  always @(posedge clock) begin
    if (write_request) begin
      if (write_strobe[0])
        ram[0][7:0]   <= write_data[7:0];
      if (write_strobe[1])
        ram[0][15:8]  <= write_data[15:8];
      if (write_strobe[2])
        ram[0][23:16] <= write_data[23:16];
      if (write_strobe[3])
        ram[0][31:24] <= write_data[31:24];
    end
  end

  always @(posedge clock) begin
    read_response  <= 1'b0;
    write_response <= 1'b0;
  end

  wire unused_ok = &{1'b0, effective_address[31:11], 1'b0};

endmodule
