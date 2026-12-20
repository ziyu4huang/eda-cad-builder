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
            q[6:0] <= {q[6:0], S}; // Only shifting the lower 7 bits, leaving q[7] unchanged
    end
    
    assign Z = q[ {A, B, C} ];
    
endmodule
