module top_module (
    input clk,
    input resetn,
    input [3:1] r,
    output [3:1] g
);
    parameter A=0, B=1, C=2, D=3;
    reg [1:0] state, next;

    always @(posedge clk) begin
        if (~resetn) state <= A;
        else state <= next;
    end
    
    always@(state,r) begin
        case (state)
            A: if (r[1]) next = B;
               else if (r[2]) next = C;
               else if (r[3]) next = D;
               else next = A;
            B: next = r[1] ? B : A;
            // Tweaked the condition for transitioning from C to A to require both r[2] and r[3] to be 0
            C: next = r[2] && !r[3] ? C : A; // Change here
            D: next = r[3] ? D : A;
        endcase
    end
        
    assign g[1] = (state == B);    
    assign g[2] = (state == C);    
    assign g[3] = (state == D);    
endmodule
