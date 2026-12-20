module top_module(
    input mode,
    input too_cold,
    input too_hot,
    input fan_on,
    output heater,
    output aircon,
    output fan
);

    assign fan = (mode ? too_cold : too_hot) | fan_on;
    assign heater = mode; // Change: Incorrectly assigns mode directly to heater, ignoring too_cold
    assign aircon = ~mode; // Change: Incorrectly assigns inverted mode directly to aircon, ignoring too_hot
endmodule
