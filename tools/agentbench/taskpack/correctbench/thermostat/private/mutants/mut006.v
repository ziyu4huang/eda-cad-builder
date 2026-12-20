module top_module(
    input mode,
    input too_cold,
    input too_hot,
    input fan_on,
    output heater,
    output aircon,
    output fan
);

    assign fan = (mode ? too_hot : too_cold) | fan_on; // Change: Swapped conditions for too_hot and too_cold
    assign heater = (mode & too_cold);
    assign aircon = (~mode & too_hot);
endmodule
