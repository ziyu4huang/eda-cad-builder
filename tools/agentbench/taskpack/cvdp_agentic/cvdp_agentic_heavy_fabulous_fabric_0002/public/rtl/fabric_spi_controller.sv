// SPDX-FileCopyrightText: © 2025 Leo Moser <leo.moser@pm.me>
// SPDX-License-Identifier: Apache-2.0

`default_nettype none

/*
This SPI controller reads a bitstream from an
SPI Flash upon receiving a start_i pulse.
The starting address can be changed using the
slot_i input.
Use the parameters to adjust for the correct
bitstream length of your fabric.
*/

module fabric_spi_controller #(
    parameter BITSTREAM_LENGTH_WORDS = 100,
    parameter SLOT_OFFSET_WORDS = 128,
    parameter NUM_SLOTS = 16,
    parameter SPI_TIMEOUT_CYCLES = 1000  // Timeout for SPI operations
)(
    input  logic  clk_i,
    input  logic  rst_ni,
    
    // Start reading data at selected slot
    input logic   start_i,
    input logic   [$clog2(NUM_SLOTS)-1:0] slot_i,
    
    // Bitstream data
    output logic [31:0] bitstream_data_o,
    output logic        bitstream_valid_o,
    
    // Reading in progress
    output logic  busy_o,
    
    // Error status
    output logic  error_o,
    
    // SPI
    output logic sclk_o,
    output logic cs_no,
    output logic mosi_o,
    input  logic miso_i
);
    // CPOL = 0, CPHA = 0

    localparam READ_CMD = 8'h03;
    
    logic [31:0] shift_register;
    logic [4:0] shift_cnt;
    logic [31:0] address_counter_words;  // Expanded to 32-bit for larger flash memories
    
    logic [$clog2(NUM_SLOTS)-1:0] slot;
    
    // Clock divider for proper SPI timing
    logic sclk_div;
    logic sclk_enable;
    
    // Timeout counter for error handling
    logic [$clog2(SPI_TIMEOUT_CYCLES)-1:0] timeout_counter;
    logic timeout_error;

    // States
    typedef enum {
        S_IDLE,
        S_LOAD_ADDR,
        S_SHIFT_ADDR,
        S_LOAD_DATA,
        S_SHIFT_DATA,
        S_WRITE_DATA,
        S_ERROR
    } state_t;
    
    state_t curr_state;
    state_t next_state;

    // SPI Clock generation with proper divider
    always_ff @(posedge clk_i, negedge rst_ni) begin
        if (!rst_ni) begin
            sclk_div <= 1'b0;
        end else if (sclk_enable) begin
            sclk_div <= ~sclk_div;
        end else begin
            sclk_div <= 1'b0;
        end
    end
    
    assign sclk_o = sclk_div;

    // Timeout counter
    always_ff @(posedge clk_i, negedge rst_ni) begin
        if (!rst_ni) begin
            timeout_counter <= '0;
            timeout_error <= 1'b0;
        end else if (curr_state == S_IDLE) begin
            timeout_counter <= '0;
            timeout_error <= 1'b0;
        end else if (curr_state == S_SHIFT_ADDR || curr_state == S_SHIFT_DATA) begin
            if (timeout_counter == SPI_TIMEOUT_CYCLES-1) begin
                timeout_error <= 1'b1;
            end else begin
                timeout_counter <= timeout_counter + 1;
            end
        end else begin
            timeout_counter <= '0;
        end
    end

    // Next state logic with error handling
    always_comb begin
        next_state = curr_state;

        case (curr_state)
            S_IDLE:
                if (start_i) next_state = S_LOAD_ADDR;
            S_LOAD_ADDR:
                next_state = S_SHIFT_ADDR;
            S_SHIFT_ADDR:
                if (timeout_error) next_state = S_ERROR;
                else if (shift_cnt == '0 && sclk_o) next_state = S_LOAD_DATA;
            S_LOAD_DATA:
                if (address_counter_words == SLOT_OFFSET_WORDS*slot+BITSTREAM_LENGTH_WORDS) next_state = S_IDLE;
                else next_state = S_SHIFT_DATA;
            S_SHIFT_DATA:
                if (timeout_error) next_state = S_ERROR;
                else if (shift_cnt == '0 && sclk_o) next_state = S_WRITE_DATA;
            S_WRITE_DATA:
                next_state = S_LOAD_DATA;
            S_ERROR:
                next_state = S_IDLE;  // Return to idle on error
        endcase
    end

    assign busy_o = 1'b1;
    assign error_o = curr_state == S_ERROR;

    // State transition
    always_ff @(posedge clk_i, negedge rst_ni) begin
            curr_state <= next_state;
    end
    
    always_ff @(posedge clk_i, negedge rst_ni) begin
        if (!rst_ni) begin
            shift_cnt <= '0;
            shift_register <= '0;
            sclk_enable <= 1'b0;
            bitstream_data_o <= '0;
            bitstream_valid_o <= '0;
            slot <= '0;
            address_counter_words <= '0;
        end else begin
            bitstream_valid_o <= 1'b0;
        
            case (curr_state)
                S_IDLE: begin
                    if (start_i) begin
                        address_counter_words <= SLOT_OFFSET_WORDS * slot_i;
                        slot <= slot_i;
                    end
                    
                    sclk_enable <= 1'b0;
                end
                S_LOAD_ADDR: begin
                    shift_cnt <= 31;
                    shift_register <= {READ_CMD, {address_counter_words[21:0], 2'b00}};
                    sclk_enable <= 1'b1;
                end
                S_SHIFT_ADDR: begin
                    // On falling edge of sclk
                    if (sclk_o && !timeout_error) begin
                        shift_cnt <= shift_cnt-1;
                        shift_register <= {shift_register[30:0], miso_i};
                    end
                end

                S_LOAD_DATA: begin
                    shift_cnt <= 31;
                    sclk_enable <= 1'b1;
                end
                S_SHIFT_DATA: begin
                    // On falling edge of sclk
                    if (sclk_o && !timeout_error) begin
                        shift_cnt <= shift_cnt-1;
                        shift_register <= {shift_register[30:0], miso_i};
                    end
                end
                S_WRITE_DATA: begin
                    address_counter_words <= address_counter_words + 1;
                    
                    bitstream_data_o <= 32'hDEADBEEF;
                    bitstream_valid_o <= 1'b1;
                end
                S_ERROR: begin
                    sclk_enable <= 1'b0;
                end
            endcase
        end
    end

    // MSB first
    assign mosi_o = shift_register[31];
    
    // CS active when not idle and not in error
    assign cs_no = !(curr_state != S_IDLE && curr_state != S_ERROR);

endmodule
