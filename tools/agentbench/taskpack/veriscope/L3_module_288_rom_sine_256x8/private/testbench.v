`timescale 1ns/1ps

module tb_rom_sine_256x8;
    reg clk;
    reg [7:0] addr;
    wire [7:0] data;

    rom_sine_256x8 uut(
        .clk(clk),
        .addr(addr),
        .data(data)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] t_addr;
        input [7:0] expected;
        begin
            test_num = test_num + 1;
            addr = t_addr;
            @(posedge clk); #1;  // Wait for registered output
            if (data === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: addr=%0d data=%0d expected=%0d", test_num, t_addr, data, expected);
            end
        end
    endtask

    initial begin
        $display("Testing ROM Sine 256x8...");
        addr = 0;
        @(posedge clk); #1;  // Initial settle

        // Key reference points: round(127.5 + 127.5 * sin(2*pi*addr/256))
        // addr=0: sin(0) = 0 -> 128
        check(8'd0,   8'd128);
        // addr=1: -> 131
        check(8'd1,   8'd131);
        // addr=16: sin(pi/8) -> 176
        check(8'd16,  8'd176);
        // addr=32: sin(pi/4) -> 218
        check(8'd32,  8'd218);
        // addr=48: sin(3pi/8) -> 245
        check(8'd48,  8'd245);
        // addr=64: sin(pi/2) = 1 -> 255
        check(8'd64,  8'd255);
        // addr=96: sin(3pi/4) -> 218
        check(8'd96,  8'd218);
        // addr=128: sin(pi) = 0 -> 128
        check(8'd128, 8'd128);
        // addr=192: sin(3pi/2) = -1 -> 0
        check(8'd192, 8'd0);
        // addr=255: -> 124
        check(8'd255, 8'd124);

        // Additional points along the wave
        check(8'd2,   8'd134);
        check(8'd4,   8'd140);
        check(8'd8,   8'd152);
        check(8'd127, 8'd131);
        check(8'd129, 8'd124);
        check(8'd160, 8'd37);
        check(8'd200, 8'd2);
        check(8'd224, 8'd37);
        check(8'd240, 8'd79);
        check(8'd250, 8'd109);

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");
        $display("=================================");
        $finish;
    end
endmodule
