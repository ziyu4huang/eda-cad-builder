module top_module(
    input mode,
    input too_cold,
    input too_hot,
    input fan_on,
    output heater,
    output aircon,
    output fan
);

    assign fan = (mode & too_cold) | (mode & too_hot) | fan_on; // Change: Added too_hot to fan condition erroneously
    assign heater = (mode & too_cold);
    assign aircon = (~mode & too_hot);
endmodule
