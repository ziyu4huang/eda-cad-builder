module top_module (
    input clk,
    input enable,
    input S,
    input A,
    input B,
    input C,
    output reg Z
);

    reg [7:0] q = 8'b00000001; // Initialized q with a non-zero value
    always @(posedge clk) begin
        if (enable)
            q <= {q[6:0], S};
    end
    
    assign Z = q[ {A, B, C} ];
    
endmodule
