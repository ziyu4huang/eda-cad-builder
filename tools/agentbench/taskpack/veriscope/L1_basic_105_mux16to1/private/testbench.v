`timescale 1ns/1ps

module tb_mux16to1;
    reg [15:0] in;
    reg [3:0] sel;
    wire y;

    // Instantiate the module under test
    mux16to1 uut (
        .in(in),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    reg expected;

    task check;
        input reg [15:0] t_in;
        input reg [3:0] t_sel;
        input reg t_expected;
        begin
            test_num = test_num + 1;
            in = t_in; sel = t_sel; #10;
            if (y === t_expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] Test %0d: in=0x%04h, sel=%0d -> y=%b", test_num, in, sel, y);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: in=0x%04h, sel=%0d -> y=%b (expected %b)", test_num, in, sel, y, t_expected);
            end
        end
    endtask

    initial begin
        $display("Testing 16-to-1 multiplexer...");

        // --- Test group 1: All zeros data, sweep all select values ---
        // Tests 1-4: All zeros should always output 0
        check(16'h0000, 4'd0,  1'b0);
        check(16'h0000, 4'd5,  1'b0);
        check(16'h0000, 4'd10, 1'b0);
        check(16'h0000, 4'd15, 1'b0);

        // --- Test group 2: All ones data, sweep all select values ---
        // Tests 5-8: All ones should always output 1
        check(16'hFFFF, 4'd0,  1'b1);
        check(16'hFFFF, 4'd4,  1'b1);
        check(16'hFFFF, 4'd11, 1'b1);
        check(16'hFFFF, 4'd15, 1'b1);

        // --- Test group 3: One-hot data patterns (single bit set) ---
        // Tests 9-16: For each select i, only in[i] = 1
        check(16'h0001, 4'd0,  1'b1);  // bit 0 set, sel=0 -> 1
        check(16'h0001, 4'd1,  1'b0);  // bit 0 set, sel=1 -> 0
        check(16'h0002, 4'd1,  1'b1);  // bit 1 set, sel=1 -> 1
        check(16'h0010, 4'd4,  1'b1);  // bit 4 set, sel=4 -> 1
        check(16'h0010, 4'd3,  1'b0);  // bit 4 set, sel=3 -> 0
        check(16'h0100, 4'd8,  1'b1);  // bit 8 set, sel=8 -> 1
        check(16'h4000, 4'd14, 1'b1);  // bit 14 set, sel=14 -> 1
        check(16'h8000, 4'd15, 1'b1);  // bit 15 set, sel=15 -> 1

        // --- Test group 4: Alternating pattern 0xAAAA = 1010_1010_1010_1010 ---
        // Tests 17-20: Even bits are 0, odd bits are 1
        check(16'hAAAA, 4'd0,  1'b0);  // bit 0 = 0
        check(16'hAAAA, 4'd1,  1'b1);  // bit 1 = 1
        check(16'hAAAA, 4'd6,  1'b0);  // bit 6 = 0
        check(16'hAAAA, 4'd7,  1'b1);  // bit 7 = 1

        // --- Test group 5: Alternating pattern 0x5555 = 0101_0101_0101_0101 ---
        // Tests 21-24: Even bits are 1, odd bits are 0
        check(16'h5555, 4'd0,  1'b1);  // bit 0 = 1
        check(16'h5555, 4'd1,  1'b0);  // bit 1 = 0
        check(16'h5555, 4'd12, 1'b1);  // bit 12 = 1
        check(16'h5555, 4'd13, 1'b0);  // bit 13 = 0

        // --- Test group 6: Nibble boundary patterns ---
        // Tests 25-28: Upper half set, lower half clear (0xFF00)
        check(16'hFF00, 4'd0,  1'b0);  // lower nibble bit -> 0
        check(16'hFF00, 4'd7,  1'b0);  // bit 7 = 0
        check(16'hFF00, 4'd8,  1'b1);  // bit 8 = 1
        check(16'hFF00, 4'd15, 1'b1);  // bit 15 = 1

        // --- Test group 7: Specific pattern 0xDEAD = 1101_1110_1010_1101 ---
        // Tests 29-32: Mixed pattern testing
        check(16'hDEAD, 4'd0,  1'b1);  // bit 0 = 1
        check(16'hDEAD, 4'd1,  1'b0);  // bit 1 = 0
        check(16'hDEAD, 4'd2,  1'b1);  // bit 2 = 1
        check(16'hDEAD, 4'd9,  1'b1);  // bit 9 = 1 (0xDE = 1101_1110, bit 9 is the 2nd bit)

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
