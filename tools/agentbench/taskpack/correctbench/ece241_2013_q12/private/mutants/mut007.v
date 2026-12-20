module top_module (
    input clk,
    input enable,
    input S,
    input A,
    input B,
    input C,
    output reg Z
);

    reg [7:0] q;
    always @(posedge clk) begin
        if (enable)
            q <= {q[5:0], S, q[7]}; // Incorrectly inserted S in the middle, preserving MSB
    end
    
    assign Z = q[ {A, B, C} ];
    
endmodule
