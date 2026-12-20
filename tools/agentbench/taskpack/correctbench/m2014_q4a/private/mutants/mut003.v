module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (!ena) // Changed if condition from (ena) to (!ena)
            q = d;
    end

endmodule
