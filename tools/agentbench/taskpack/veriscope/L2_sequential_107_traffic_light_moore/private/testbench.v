`timescale 1ns/1ps
module tb;
    reg clk, rst, sensor;
    wire [1:0] light;
    traffic_light_moore dut(.clk(clk), .rst(rst), .sensor(sensor), .light(light));
    initial clk = 0;
    always #5 clk = ~clk;
    integer fail;
    initial begin
        fail = 0; rst = 1; sensor = 0;
        @(posedge clk); #1; @(posedge clk); #1; rst = 0;
        @(posedge clk); #1;
        if (light !== 2'b00) fail = fail + 1; // RED
        sensor = 1; @(posedge clk); #1;
        if (light !== 2'b10) fail = fail + 1; // GREEN
        sensor = 0; @(posedge clk); #1;
        if (light !== 2'b01) fail = fail + 1; // YELLOW
        @(posedge clk); #1;
        if (light !== 2'b00) fail = fail + 1; // RED
        if (fail == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail);
        $finish;
    end
endmodule
