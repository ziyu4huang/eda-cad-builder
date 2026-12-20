module top_module(
    input mode,
    input too_cold,
    input too_hot,
    input fan_on,
    output heater,
    output aircon,
    output fan
);

    assign fan = fan_on; // Change: Only fan_on controls the fan, ignoring heating or cooling
    assign heater = (mode & too_cold);
    assign aircon = (~mode & too_hot);
endmodule
