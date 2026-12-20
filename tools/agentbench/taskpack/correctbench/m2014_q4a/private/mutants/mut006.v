module top_module (
    input d,
    input ena,
    output logic q
);

    always@(*) begin
        if (ena)
            q = d;
        else
            q = 0; // Added else condition to set q to 0
    end

endmodule
