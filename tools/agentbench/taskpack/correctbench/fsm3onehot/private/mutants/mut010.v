module top_module (
    input in,
    input [3:0] state,
    output reg [3:0] next_state,
    output out
);
    parameter A=0, B=1, C=2, D=3;
    
    assign next_state[A] = (state[A] | state[C]) & ~in; // No change
    assign next_state[B] = (state[A] | state[B]) & in; // Removed state[D] from condition
    assign next_state[C] = (state[B] | state[D]) & ~in; // No change
    assign next_state[D] = state[C] & in; // No change
    
    assign out = (state[D]); // No change
    
endmodule
