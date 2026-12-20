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
            q <= {q[6:0], q[7]}; // Recirculating the MSB instead of shifting in S
    end
    
    assign Z = q[ {A, B, C} ];
    
endmodule
