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
        // Incorrect condition: changed 'if (enable)' to 'if (!enable)', inverting the enable condition
        if (!enable)
            q <= {q[6:0], S};
    end
    
    assign Z = q[ {A, B, C} ];
    
endmodule
