`timescale 1ns/1ps

module tb_dds_waveform;

    reg        clk;
    reg        rst;
    reg [15:0] freq_word;
    reg  [1:0] wave_sel;
    wire [7:0] wave_out;

    dds_waveform uut (
        .clk(clk),
        .rst(rst),
        .freq_word(freq_word),
        .wave_sel(wave_sel),
        .wave_out(wave_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_result;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (wave_out === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0d exp %0d",
                         test_num, test_desc, wave_out, expected);
            end
        end
    endtask

    integer i;
    reg [7:0] prev_val;
    reg saw_ok;
    reg [15:0] expected_phase;
    reg [7:0] exp_saw;

    initial begin
        $display("Testing DDS Waveform Generator...");

        // Initialize
        rst = 1; freq_word = 16'd0; wave_sel = 2'b00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_result(8'd0, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;

        // ---- Test Sawtooth (wave_sel = 00) ----
        wave_sel = 2'b00;
        freq_word = 16'h0100; // increment phase upper byte by 1 each clock

        // After reset release, phase_acc is 0. Next posedge will add freq_word.
        // Output is registered, so it takes one cycle to see the new phase.
        // Clock 1: phase_acc becomes 0x0100, saw = 0x01, registered next cycle
        // Clock 2: output = 0x01, phase_acc = 0x0200
        @(posedge clk); #1; // phase_acc = 0x0100, wave_out = saw(0x00) = 0 (uses old phase)
        // wave_out is registered at same edge as phase_acc update
        // The reference computes: phase from current phase_acc, then registers wave_out
        // So at this edge: phase_acc is updated to 0x0100, and wave_out captures saw from previous phase_acc (0)
        check_result(8'd0, "Sawtooth first tick phase=0");

        @(posedge clk); #1; // phase_acc = 0x0200, wave_out captures saw from 0x0100 -> 1
        check_result(8'd1, "Sawtooth phase=1");

        @(posedge clk); #1; // phase_acc = 0x0300, wave_out = 2
        check_result(8'd2, "Sawtooth phase=2");

        @(posedge clk); #1;
        check_result(8'd3, "Sawtooth phase=3");

        // Test with larger freq_word
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 16'h1000; // phase upper byte increments by 16 each cycle
        @(posedge clk); #1;
        check_result(8'd0, "Sawtooth large step, first");

        @(posedge clk); #1;
        check_result(8'd16, "Sawtooth large step, second");

        @(posedge clk); #1;
        check_result(8'd32, "Sawtooth large step, third");

        // ---- Test Square (wave_sel = 01) ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        wave_sel = 2'b01;
        freq_word = 16'h0100;

        @(posedge clk); #1;
        check_result(8'd0, "Square phase=0 (MSB=0)");

        // Advance to phase where MSB = 1 (phase >= 128)
        freq_word = 16'h4000; // phase upper byte increments by 64
        // Need to reset to get clean start
        rst = 1;
        @(posedge clk); #1;
        rst = 0;

        @(posedge clk); #1; // phase_acc=0x4000, wave_out uses old phase 0 -> 0
        check_result(8'd0, "Square: output for phase=0");

        @(posedge clk); #1; // phase_acc=0x8000, wave_out uses phase=0x40 (64), MSB=0 -> 0
        check_result(8'd0, "Square: phase=64, MSB=0 -> 0");

        @(posedge clk); #1; // phase_acc=0xC000, wave_out uses phase=0x80 (128), MSB=1 -> 255
        check_result(8'd255, "Square: phase=128, MSB=1 -> 255");

        @(posedge clk); #1; // phase_acc=0x0000 (wrap), wave_out uses phase=0xC0 (192), MSB=1 -> 255
        check_result(8'd255, "Square: phase=192, MSB=1 -> 255");

        @(posedge clk); #1; // phase_acc=0x4000, wave_out uses phase=0x00 (wrap), MSB=0 -> 0
        check_result(8'd0, "Square: phase wraps to 0 -> 0");

        // ---- Test Sine (wave_sel = 10) ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        wave_sel = 2'b10;
        freq_word = 16'h0100; // phase increments by 1

        // Phase = 0: quadrant 0, addr = 0, table[0] = 128
        @(posedge clk); #1; // phase_acc = 0x0100, wave_out captures sine(phase=0) = table[0] = 128
        check_result(8'd128, "Sine phase=0, Q0, val=128");

        @(posedge clk); #1; // wave_out captures sine(phase=1) = table[1] = 131
        check_result(8'd131, "Sine phase=1, Q0, val=131");

        @(posedge clk); #1;
        check_result(8'd134, "Sine phase=2, Q0, val=134");

        // Jump to quadrant 1 boundary: phase = 64 (0x40)
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 16'h4000; // phase increments by 64

        @(posedge clk); #1; // phase_acc=0x4000, captures sine(phase=0) = 128
        check_result(8'd128, "Sine phase=0 before Q1 jump");

        @(posedge clk); #1; // phase_acc=0x8000, captures sine(phase=64=0x40)
        // Q1: phase[7:6]=01, addr=~phase[5:0]=~0=63, table[63]=240
        check_result(8'd240, "Sine phase=64, Q1, val=240");

        @(posedge clk); #1; // phase_acc=0xC000, captures sine(phase=128=0x80)
        // Q2: phase[7:6]=10, addr=phase[5:0]=0, table[0]=128, 255-128=127
        check_result(8'd127, "Sine phase=128, Q2, val=127");

        @(posedge clk); #1; // phase_acc=0x0000, captures sine(phase=192=0xC0)
        // Q3: phase[7:6]=11, addr=~phase[5:0]=~0=63, table[63]=240, 255-240=15
        check_result(8'd15, "Sine phase=192, Q3, val=15");

        // ---- Test Triangle (wave_sel = 11) ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        wave_sel = 2'b11;
        freq_word = 16'h0100;

        // Phase = 0: MSB=0, tri_up = 0*2 = 0
        @(posedge clk); #1;
        check_result(8'd0, "Triangle phase=0");

        @(posedge clk); #1; // phase=1, tri_up = 1*2 = 2
        check_result(8'd2, "Triangle phase=1");

        @(posedge clk); #1; // phase=2, tri_up = 2*2 = 4
        check_result(8'd4, "Triangle phase=2");

        // Jump near peak: phase = 127 -> MSB=0, lower7=127, up=254
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 16'h7F00; // phase = 127

        @(posedge clk); #1; // captures tri(phase=0) = 0
        check_result(8'd0, "Triangle before peak, phase=0");

        @(posedge clk); #1; // captures tri(phase=127)
        // MSB=0, lower7=127, up = 127*2 = 254
        check_result(8'd254, "Triangle phase=127, peak=254");

        // Test descending side: phase=128, MSB=1, lower7=0, down = ~(0*2) = 255
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 16'h8000;

        @(posedge clk); #1; // captures tri(phase=0)
        check_result(8'd0, "Triangle start before desc");

        @(posedge clk); #1; // captures tri(phase=128)
        // MSB=1, lower7=0, down = ~{0,1'b0} = ~0 = 255
        check_result(8'd255, "Triangle phase=128, desc start=255");

        // Phase=192: MSB=1, lower7=64, down = ~{64,1'b0} = ~128 = 127
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        freq_word = 16'hC000;

        @(posedge clk); #1;
        check_result(8'd0, "Triangle phase=0 before 192");

        @(posedge clk); #1; // captures tri(phase=192)
        // MSB=1, lower7=64, {64,0}=128, ~128 = 127
        check_result(8'd127, "Triangle phase=192, mid desc=127");

        // ---- Test reset during operation ----
        freq_word = 16'h1000;
        wave_sel = 2'b00;
        rst = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check_result(8'd0, "Reset clears output");

        rst = 0;
        @(posedge clk); #1;
        check_result(8'd0, "After reset, starts from 0");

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

    // Timeout
    initial begin
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
