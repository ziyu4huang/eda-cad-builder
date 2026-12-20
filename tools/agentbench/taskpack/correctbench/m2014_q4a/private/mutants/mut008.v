module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena) begin
            q = d;
            q = !q; // Added line to invert q right after assigning it
        end
    end

endmodule
