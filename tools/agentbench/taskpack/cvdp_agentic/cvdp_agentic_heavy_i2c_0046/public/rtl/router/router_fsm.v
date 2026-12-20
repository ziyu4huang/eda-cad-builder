// Module: fsm
// Purpose: Controls the flow of packets into one of three FIFOs based on their availability,
// handles packet data loading, manages parity, and deals with full FIFO conditions gracefully.

module router_fsm(clock, resetn, pkt_valid, data_in, fifo_full,
           fifo_empty_0, fifo_empty_1, fifo_empty_2,
           soft_reset_0, soft_reset_1, soft_reset_2,
           parity_done, low_packet_valid,
           write_enb_reg, detect_add, ld_state, laf_state,
           lfd_state, full_state, rst_int_reg, busy);

// 2-bit input indicates the destination FIFO for the packet (0 to 2)
input [1:0] data_in;

// Standard control and status inputs
input clock;                  // System clock
input resetn;                 // Active-low synchronous reset
input pkt_valid;              // Indicates valid packet arrival
input fifo_full;              // High when the selected FIFO is full

// FIFO empty status signals for each of the three FIFOs
input fifo_empty_0, fifo_empty_1, fifo_empty_2;

// Individual soft reset controls for each FIFO
input soft_reset_0, soft_reset_1, soft_reset_2;

// Parity handling
input parity_done;            // Indicates parity byte has been processed
input low_packet_valid;       // Low when last byte of packet received

// Output signals driven by FSM state
output write_enb_reg;         // Enables write to FIFO
output detect_add;            // Asserted when in DECODE_ADDRESS state
output ld_state;              // Asserted in LOAD_DATA state
output laf_state;             // Asserted in LOAD_AFTER_FULL state
output lfd_state;             // Asserted in LOAD_FIRST_DATA state
output full_state;            // Asserted in FIFO_FULL_STATE
output rst_int_reg;           // Asserted in CHECK_PARITY_ERROR state
output busy;                  // Indicates FSM is busy (not idle)

// FSM State Declarations
parameter DECODE_ADDRESS     = 3'b000, // Wait for new valid packet and determine target FIFO
          LOAD_FIRST_DATA    = 3'b001, // First byte of the packet is loaded
          WAIT_TILL_EMPTY    = 3'b010, // Wait if target FIFO is currently not empty
          LOAD_DATA          = 3'b011, // Load remaining packet data
          LOAD_PARITY        = 3'b100, // Load parity byte after all data is loaded
          FIFO_FULL_STATE    = 3'b101, // Hold here if FIFO gets full during load
          LOAD_AFTER_FULL    = 3'b110, // Resume loading after FIFO is no longer full
          CHECK_PARITY_ERROR = 3'b111; // Wait until FIFO can accept new data after parity load

// Internal FSM state registers
reg [2:0] next_state, present_state;

//==================//
// STATE TRANSITION //
//==================//

// Sequential block to update FSM state on every clock edge
always @(posedge clock) begin
  if (~resetn)
    // On global reset, go to DECODE_ADDRESS state
    present_state <= DECODE_ADDRESS;
  else if (soft_reset_0 || soft_reset_1 || soft_reset_2)
    // On soft reset from any FIFO, return to DECODE_ADDRESS
    present_state <= DECODE_ADDRESS;
  else
    // Otherwise, transition to the next state
    present_state <= next_state;
end

//========================//
// NEXT STATE LOGIC BLOCK //
//========================//

always @(*) begin
  // Default: stay in current state
  next_state = present_state;

  case (present_state)
  
    //======================//
    // STATE: DECODE_ADDRESS
    //======================//
    // Wait for pkt_valid and decide where to send the packet
    DECODE_ADDRESS: begin
      // If packet is valid and corresponding FIFO is empty → start loading
      if (pkt_valid && data_in == 2'd0 && fifo_empty_0)
        next_state = LOAD_FIRST_DATA;

      // If FIFO is not empty → wait until it is
      else if (pkt_valid && data_in == 2'd1 && fifo_empty_1)
        next_state = WAIT_TILL_EMPTY;
    end

    //======================//
    // STATE: LOAD_FIRST_DATA
    //======================//
    // First byte of the packet is loaded here
    LOAD_FIRST_DATA:
      next_state = LOAD_PARITY;

    //======================//
    // STATE: WAIT_TILL_EMPTY
    //======================//
    // Continuously monitor FIFO until it becomes empty
    WAIT_TILL_EMPTY: begin
        if (!fifo_empty_0 || !fifo_empty_1 || !fifo_empty_2)
        next_state = LOAD_FIRST_DATA;
      else
        next_state = WAIT_TILL_EMPTY;
    end

    //======================//
    // STATE: LOAD_DATA
    //======================//
    // Load packet bytes into FIFO
    LOAD_DATA: begin
      if (fifo_full)
        // If FIFO gets full mid-transfer, pause
        next_state = FIFO_FULL_STATE;
    end

    //======================//
    // STATE: LOAD_PARITY
    //======================//
    // Load parity byte into FIFO
    LOAD_PARITY:
      next_state = LOAD_PARITY;

    //======================//
    // STATE: FIFO_FULL_STATE
    //======================//
    // FIFO is full; wait here until space becomes available
    FIFO_FULL_STATE: begin
      if (~fifo_full)
        next_state = LOAD_AFTER_FULL;
      else
        next_state = FIFO_FULL_STATE;
    end

    //======================//
    // STATE: LOAD_AFTER_FULL
    //======================//
    // Resume loading data or parity after FIFO is no longer full
    LOAD_AFTER_FULL: begin
      if (parity_done)
        next_state = LOAD_DATA;
      else if (low_packet_valid)
        next_state = DECODE_ADDRESS;
      else
        next_state = WAIT_TILL_EMPTY;
    end

    //======================//
    // STATE: CHECK_PARITY_ERROR
    //======================//
    // Wait until FIFO can accept new data (parity might be last byte)

  endcase
end

//===========================//
// OUTPUT SIGNAL ASSIGNMENTS //
//===========================//

// Assert when in address decode state
assign detect_add   = ~(present_state == DECODE_ADDRESS);

// Assert when loading first byte
assign lfd_state    = (present_state == LOAD_FIRST_DATA);

// Assert when loading data bytes
assign ld_state     = (present_state == LOAD_DATA);

// Assert when in state after FIFO was full
assign laf_state    = (present_state == LOAD_AFTER_FULL);

// Assert when in FIFO full wait state
assign full_state   = (present_state == FIFO_FULL_STATE);

// Assert during parity check state (could be used to reset internal parity register)
assign rst_int_reg  = (present_state == LOAD_PARITY);

// Assert when FSM is doing any meaningful work (not idle)
assign busy = (present_state != DECODE_ADDRESS    ||
               present_state != LOAD_PARITY);

// Enable FIFO write during valid data or parity transfers
assign write_enb_reg = (present_state == LOAD_DATA);

endmodule
