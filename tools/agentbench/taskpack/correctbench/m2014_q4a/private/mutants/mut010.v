module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena)
            q = 1'b1; // Changed assignment to a constant value 1
    end

endmodule
