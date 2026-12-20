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
    // Change: Added redundant condition for heater and aircon, simulating a bug
    assign heater = (mode & too_cold) | (mode & too_hot);
    assign aircon = (~mode & too_hot) | (~mode & too_cold);
endmodule
