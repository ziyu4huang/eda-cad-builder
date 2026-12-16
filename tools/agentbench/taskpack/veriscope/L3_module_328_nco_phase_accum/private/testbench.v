`timescale 1ns/1ps

module tb_nco_16bit;

    reg clk;
    reg rst;
    reg [15:0] freq_word;
    wire [15:0] phase_out;
    wire [7:0] sine_out;

    nco_16bit uut (
        .clk(clk),
        .rst(rst),
        .freq_word(freq_word),
        .phase_out(phase_out),
        .sine_out(sine_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    // Expected sine table values
    reg [7:0] sine_table [0:63];
    initial begin
        sine_table[0]  = 8'd128; sine_table[1]  = 8'd140;
        sine_table[2]  = 8'd152; sine_table[3]  = 8'd165;
        sine_table[4]  = 8'd176; sine_table[5]  = 8'd188;
        sine_table[6]  = 8'd198; sine_table[7]  = 8'd208;
        sine_table[8]  = 8'd218; sine_table[9]  = 8'd226;
        sine_table[10] = 8'd234; sine_table[11] = 8'd240;
        sine_table[12] = 8'd245; sine_table[13] = 8'd250;
        sine_table[14] = 8'd253; sine_table[15] = 8'd254;
        sine_table[16] = 8'd255; sine_table[17] = 8'd254;
        sine_table[18] = 8'd253; sine_table[19] = 8'd250;
        sine_table[20] = 8'd245; sine_table[21] = 8'd240;
        sine_table[22] = 8'd234; sine_table[23] = 8'd226;
        sine_table[24] = 8'd218; sine_table[25] = 8'd208;
        sine_table[26] = 8'd198; sine_table[27] = 8'd188;
        sine_table[28] = 8'd176; sine_table[29] = 8'd165;
        sine_table[30] = 8'd152; sine_table[31] = 8'd140;
        sine_table[32] = 8'd128; sine_table[33] = 8'd115;
        sine_table[34] = 8'd103; sine_table[35] = 8'd90;
        sine_table[36] = 8'd79;  sine_table[37] = 8'd67;
        sine_table[38] = 8'd57;  sine_table[39] = 8'd47;
        sine_table[40] = 8'd37;  sine_table[41] = 8'd29;
        sine_table[42] = 8'd21;  sine_table[43] = 8'd15;
        sine_table[44] = 8'd10;  sine_table[45] = 8'd5;
        sine_table[46] = 8'd2;   sine_table[47] = 8'd1;
        sine_table[48] = 8'd0;   sine_table[49] = 8'd1;
        sine_table[50] = 8'd2;   sine_table[51] = 8'd5;
        sine_table[52] = 8'd10;  sine_table[53] = 8'd15;
        sine_table[54] = 8'd21;  sine_table[55] = 8'd29;
        sine_table[56] = 8'd37;  sine_table[57] = 8'd47;
        sine_table[58] = 8'd57;  sine_table[59] = 8'd67;
        sine_table[60] = 8'd79;  sine_table[61] = 8'd90;
        sine_table[62] = 8'd103; sine_table[63] = 8'd115;
    end

    task check_nco;
        input [15:0] exp_phase;
        input [7:0] exp_sine;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (phase_out === exp_phase && sine_out === exp_sine) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - phase=0x%04h (exp 0x%04h), sine=%0d (exp %0d)",
                         test_num, test_desc, phase_out, exp_phase, sine_out, exp_sine);
            end
        end
    endtask

    reg [15:0] expected_phase;
    reg [5:0] lut_index;
    reg [7:0] expected_sine;

    initial begin
        $display("Testing NCO 16-bit...");

        // Initialize
        rst = 1;
        freq_word = 16'd0;

        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check_nco(16'd0, 8'd128, "Reset state");

        rst = 0;

        // Test 1: freq_word = 0, phase should not change
        freq_word = 16'd0;
        @(posedge clk); #1;
        check_nco(16'd0, 8'd128, "freq=0, no change");

        @(posedge clk); #1;
        check_nco(16'd0, 8'd128, "freq=0, still no change");

        // Test 2: freq_word = 1024 (0x0400) - phase advances by 1024 each cycle
        // Top 6 bits advance by 1 each cycle -> steps through sine table sequentially
        freq_word = 16'd1024;

        // Run 64 cycles to complete one full sine period
        expected_phase = 16'd0;
        for (i = 0; i < 64; i = i + 1) begin
            @(posedge clk); #1;
            expected_phase = expected_phase + 16'd1024;
            lut_index = expected_phase[15:10];
            expected_sine = sine_table[lut_index];
            test_num = test_num + 1;
            if (phase_out === expected_phase && sine_out === expected_sine) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Step %0d - phase=0x%04h (exp 0x%04h), sine=%0d (exp %0d)",
                         test_num, i, phase_out, expected_phase, sine_out, expected_sine);
            end
        end

        // After 64 cycles with freq=1024, phase should wrap to 0
        check_nco(16'd0, 8'd128, "Full period wrap to 0");

        // Test 3: freq_word = 2048 (0x0800) - phase advances by 2 in top 6 bits
        // Should skip every other table entry
        freq_word = 16'd2048;
        expected_phase = 16'd0; // current phase is 0 after wrap

        for (i = 0; i < 8; i = i + 1) begin
            @(posedge clk); #1;
            expected_phase = expected_phase + 16'd2048;
            lut_index = expected_phase[15:10];
            expected_sine = sine_table[lut_index];
            test_num = test_num + 1;
            if (phase_out === expected_phase && sine_out === expected_sine) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: freq=2048 step %0d - phase=0x%04h (exp 0x%04h), sine=%0d (exp %0d)",
                         test_num, i, phase_out, expected_phase, sine_out, expected_sine);
            end
        end

        // Test 4: freq_word = 16384 (0x4000) - phase top 6 bits advance by 16 each cycle
        // Very fast oscillation
        freq_word = 16'd16384;
        expected_phase = expected_phase; // continue from current phase

        for (i = 0; i < 4; i = i + 1) begin
            @(posedge clk); #1;
            expected_phase = expected_phase + 16'd16384;
            lut_index = expected_phase[15:10];
            expected_sine = sine_table[lut_index];
            test_num = test_num + 1;
            if (phase_out === expected_phase && sine_out === expected_sine) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: freq=16384 step %0d - phase=0x%04h (exp 0x%04h), sine=%0d (exp %0d)",
                         test_num, i, phase_out, expected_phase, sine_out, expected_sine);
            end
        end

        // Test 5: Reset in the middle
        rst = 1;
        @(posedge clk); #1;
        check_nco(16'd0, 8'd128, "Mid-operation reset");

        rst = 0;
        freq_word = 16'd1;

        // With freq_word = 1, top 6 bits don't change for 1024 cycles
        // So sine_out should stay at 128 (index 0)
        @(posedge clk); #1;
        check_nco(16'd1, 8'd128, "freq=1, phase=1, sine=128");

        @(posedge clk); #1;
        check_nco(16'd2, 8'd128, "freq=1, phase=2, sine=128");

        // Test 6: freq_word = 65535 (max), rapid phase changes
        freq_word = 16'hFFFF;
        expected_phase = 16'd2;
        @(posedge clk); #1;
        expected_phase = expected_phase + 16'hFFFF;
        lut_index = expected_phase[15:10];
        expected_sine = sine_table[lut_index];
        check_nco(expected_phase, expected_sine, "freq=0xFFFF step 1");

        @(posedge clk); #1;
        expected_phase = expected_phase + 16'hFFFF;
        lut_index = expected_phase[15:10];
        expected_sine = sine_table[lut_index];
        check_nco(expected_phase, expected_sine, "freq=0xFFFF step 2");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
