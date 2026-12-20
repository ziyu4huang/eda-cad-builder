module top_module(
    input mode,
    input too_cold,
    input too_hot,
    input fan_on,
    output heater,
    output aircon,
    output fan
);

    assign fan = (mode ? too_cold : too_hot); // Change: Removed | fan_on, so fan control doesn't include manual fan on
    assign heater = (mode & too_cold);
    assign aircon = (~mode & too_hot);
endmodule
