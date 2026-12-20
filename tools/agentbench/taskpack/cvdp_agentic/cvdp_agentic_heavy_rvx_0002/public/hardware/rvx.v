
// ----------------------------------------------------------------------------
// Copyright (c) 2020-2025 RVX contributors
//
// This work is licensed under the MIT License, see LICENSE file for details.
// SPDX-License-Identifier: MIT
// ----------------------------------------------------------------------------

module rvx #(parameter CLOCK_FREQUENCY = 50000000, //clk
             parameter UART_BAUD_RATE = 9600,
             parameter MEMORY_SIZE = 8192,
             parameter MEMORY_INIT_FILE = "",
             parameter BOOT_ADDRESS = 32'h00000000,
             parameter GPIO_WIDTH = 1,
             parameter SPI_NUM_CHIP_SELECT = 1)
(
  input   wire                            clock,
  input   wire                            reset,
  input   wire                            halt,
  input   wire                            uart_rx,
  output  wire                            uart_tx,
  input   wire  [GPIO_WIDTH-1:0]          gpio_input,
  output  wire  [GPIO_WIDTH-1:0]          gpio_oe,
  output  wire  [GPIO_WIDTH-1:0]          gpio_output,
  output  wire                            sclk,
  output  wire                            pico,
  input   wire                            poci,
  output  wire  [SPI_NUM_CHIP_SELECT-1:0] cs
);

localparam NUM_DEVICES = 4;  

localparam D0_RAM  = 0;
localparam D1_UART = 1;
localparam D2_MTIMER = 2;
localparam D3_GPIO = 3;
localparam D4_SPI  = 4;

wire [NUM_DEVICES*32-1:0] device_start_address;
wire [NUM_DEVICES*32-1:0] device_region_size;

assign device_start_address[32*D0_RAM +: 32] = 32'h00000000;
assign device_region_size[32*D0_RAM +: 32]   = MEMORY_SIZE;

assign device_start_address[32*D1_UART +: 32] = 32'h00000010; 
assign device_region_size[32*D1_UART +: 32]   = 16;

assign device_start_address[32*D3_GPIO +: 32] = 32'h80020000;
assign device_region_size[32*D3_GPIO +: 32]   = 32;


wire [31:0] manager_rw_address;
wire [31:0] manager_read_data;
wire        manager_read_request;
wire        manager_read_response;
wire [31:0] manager_write_data;
wire [3:0]  manager_write_strobe;
wire        manager_write_request;
wire        manager_write_response;

wire [31:0] device_rw_address;
wire [NUM_DEVICES-1:0]    device_read_response;
wire [31:0] device_write_data;
wire [3:0]  device_write_strobe;
wire [NUM_DEVICES-1:0]    device_write_request;
wire [NUM_DEVICES-1:0]    device_write_response;

wire [63:0] real_time_clock = 64'hFFFFFFFFFFFFFFFF; 

wire [15:0] irq_fast = 16'h0000;
wire        irq_external = 1'b1;  
wire        irq_timer;
wire        irq_software = 1'b0;

wire [15:0] irq_fast_response;
wire        irq_external_response;
wire        irq_timer_response;
wire        irq_software_response;

wire irq_uart;
wire irq_uart_response;

assign irq_uart_response = irq_fast_response[0];

rvx_core #(.BOOT_ADDRESS(BOOT_ADDRESS)) rvx_core_instance (
  .clock(clock), .reset(reset), .halt(halt),
  .rw_address(manager_rw_address),
  .read_data(manager_read_data),
  .read_request(manager_read_request),
  .read_response(manager_read_response),
  .write_data(manager_write_data),
  .write_strobe(manager_write_strobe),
  .write_request(manager_write_request),
  .write_response(manager_write_response),
  .irq_fast(irq_fast),
  .irq_external(irq_external),
  .irq_timer(irq_timer),
  .irq_software(irq_software),
  .irq_fast_response(irq_fast_response),
  .irq_external_response(irq_external_response),
  .irq_timer_response(irq_timer_response),
  .irq_software_response(irq_software_response),
  .real_time_clock(real_time_clock)
);

rvx_bus #(.NUM_DEVICES(NUM_DEVICES)) rvx_bus_instance (
  .clock(clock), .reset(reset),
  .manager_rw_address(manager_rw_address),
  .manager_read_data(manager_read_data),
  .manager_read_request(manager_read_request),
  .manager_read_response(manager_read_response),
  .manager_write_data(manager_write_data),
  .manager_write_strobe(manager_write_strobe),
  .manager_write_request(manager_write_request),
  .manager_write_response(manager_write_response),
  .device_rw_address(device_rw_address),
  .device_read_data(device_read_data),
  .device_read_request(device_read_request),
  .device_read_response(device_read_response),
  .device_write_data(device_write_data),
  .device_write_strobe(device_write_strobe),
  .device_write_request(device_write_request),
  .device_write_response(device_write_response),
  .device_start_address(device_start_address),
  .device_region_size(device_region_size)
);

rvx_ram #(.MEMORY_SIZE(MEMORY_SIZE), .MEMORY_INIT_FILE(MEMORY_INIT_FILE)) rvx_ram_instance (
  .clock(clock), .reset(reset),
  .rw_address(device_rw_address),
  .read_data(device_read_data[32*D0_RAM +: 32]),
  .read_request(device_read_request[D0_RAM]),
  .read_response(device_read_response[D0_RAM]),
  .write_data(device_write_data),
  .write_strobe(device_write_strobe),
  .write_request(device_write_request[D0_RAM]),
  .write_response(device_write_response[D0_RAM])
);

rvx_uart #(.CLOCK_FREQUENCY(CLOCK_FREQUENCY), .UART_BAUD_RATE(UART_BAUD_RATE)) rvx_uart_instance (
  .clock(clock), .reset(reset),
  .rw_address(device_rw_address[4:0]),
  .read_data(device_read_data[32*D1_UART +: 32]),
  .read_request(device_read_request[D1_UART]),
  .read_response(device_read_response[D1_UART]),
  .write_data(device_write_data[7:0]),
  .write_request(device_write_request[D1_UART]),
  .write_response(device_write_response[D1_UART]),
  .uart_tx(uart_tx), .uart_rx(uart_rx),
  .uart_irq(irq_uart), .uart_irq_response(irq_uart_response)
);

rvx_mtimer rvx_mtimer_instance (
  .clock(clock), .reset(reset),
  .rw_address(device_rw_address[4:0]),
  .read_data(device_read_data[32*D2_MTIMER +: 32]),
  .read_request(device_read_request[D2_MTIMER]),
  .read_response(device_read_response[D2_MTIMER]),
  .write_data(device_write_data),
  .write_strobe(device_write_strobe),
  .write_request(device_write_request[D2_MTIMER]),
  .write_response(device_write_response[D2_MTIMER]),
  .irq(irq_timer)
);

rvx_gpio #(.GPIO_WIDTH(GPIO_WIDTH)) rvx_gpio_instance (
  .clock(clock), .reset(reset),
  .rw_address(device_rw_address[4:0]),
  .read_data(device_read_data[32*D3_GPIO +: 32]),
  .read_request(device_read_request[D3_GPIO]),
  .read_response(device_read_response[D3_GPIO]),
  .write_data(device_write_data[GPIO_WIDTH-1:0]),
  .write_strobe(device_write_strobe),
  .write_request(device_write_request[D3_GPIO]),
  .write_response(device_write_response[D3_GPIO]),
  .gpio_input(gpio_input),
  .gpio_oe(gpio_oe),
  .gpio_output(gpio_output)
);


endmodule
