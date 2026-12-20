module top_module (
    input d,
    input ena,
    output logic q
);

    logic temp; // Added a temporary logic variable
    always@(*) begin
        if (ena)
            temp = d; // Changed direct assignment to q with temp variable
        q = temp;
    end

endmodule
