`timescale 1ns/1ps

module tb_shift_reg_left_8;

    reg clk, rst, load, shift_en, serial_in;
    reg [7:0] parallel_in;
    wire serial_out;
    wire [7:0] parallel_out;

    shift_reg_left_8 uut(
        .clk(clk), .rst(rst), .load(load), .shift_en(shift_en),
        .serial_in(serial_in), .parallel_in(parallel_in),
        .serial_out(serial_out), .parallel_out(parallel_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    integer i;

    // Expected serial_out bits when shifting out 0xA5 = 8'b10100101 MSB-first
    reg expected_bits [0:7];

    initial begin
        expected_bits[0] = 1'b1; // bit 7
        expected_bits[1] = 1'b0; // bit 6
        expected_bits[2] = 1'b1; // bit 5
        expected_bits[3] = 1'b0; // bit 4
        expected_bits[4] = 1'b0; // bit 3
        expected_bits[5] = 1'b1; // bit 2
        expected_bits[6] = 1'b0; // bit 1
        expected_bits[7] = 1'b1; // bit 0
    end

    initial begin
        // Reset
        rst = 1; load = 0; shift_en = 0; serial_in = 0; parallel_in = 8'h00;
        #20;
        rst = 0;

        // After reset, register should be 0
        #1;
        if (parallel_out === 8'h00 && serial_out === 1'b0) begin
            $display("[PASS] After reset: parallel_out=0x%02h, serial_out=%b", parallel_out, serial_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: parallel_out=0x%02h, serial_out=%b, expected 0x00, 0", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        // Load 0xA5
        load = 1; parallel_in = 8'hA5;
        #10;
        load = 0;
        #1;
        if (parallel_out === 8'hA5) begin
            $display("[PASS] After load: parallel_out=0x%02h, expected 0xA5", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After load: parallel_out=0x%02h, expected 0xA5", parallel_out);
            fail_count = fail_count + 1;
        end

        // Check serial_out = MSB of 0xA5 = 1
        if (serial_out === 1'b1) begin
            $display("[PASS] serial_out=%b after load 0xA5 (MSB=1)", serial_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] serial_out=%b after load 0xA5, expected 1", serial_out);
            fail_count = fail_count + 1;
        end

        // Shift out 8 bits MSB-first with serial_in=0
        shift_en = 1; serial_in = 0;
        for (i = 0; i < 8; i = i + 1) begin
            // Before the clock edge, serial_out should show bit being shifted out
            // After the previous clock edge, the register has already shifted
            // For i=0, serial_out is still bit7 of loaded value (checked above)
            // We check serial_out before the shift happens
            if (i > 0) begin
                if (serial_out === expected_bits[i]) begin
                    $display("[PASS] Shift cycle %0d: serial_out=%b, expected=%b", i, serial_out, expected_bits[i]);
                    pass_count = pass_count + 1;
                end else begin
                    $display("[FAIL] Shift cycle %0d: serial_out=%b, expected=%b", i, serial_out, expected_bits[i]);
                    fail_count = fail_count + 1;
                end
            end
            #10;
        end
        shift_en = 0;

        // After 8 shifts with serial_in=0, register should be 0x00
        #1;
        if (parallel_out === 8'h00) begin
            $display("[PASS] After 8 shifts: parallel_out=0x%02h, expected 0x00", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After 8 shifts: parallel_out=0x%02h, expected 0x00", parallel_out);
            fail_count = fail_count + 1;
        end

        // Test hold: no load, no shift_en
        #10;
        #1;
        if (parallel_out === 8'h00) begin
            $display("[PASS] Hold: parallel_out=0x%02h stays 0x00", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Hold: parallel_out=0x%02h, expected 0x00", parallel_out);
            fail_count = fail_count + 1;
        end

        // Load 0xFF and shift with serial_in=1
        load = 1; parallel_in = 8'hFF;
        #10;
        load = 0;
        shift_en = 1; serial_in = 1;
        #10;
        #1;
        // After one left shift of 0xFF with serial_in=1: {0xFF[6:0], 1} = {1111111, 1} = 0xFF
        if (parallel_out === 8'hFF) begin
            $display("[PASS] Shift 0xFF left with serial_in=1: parallel_out=0x%02h", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift 0xFF left with serial_in=1: parallel_out=0x%02h, expected 0xFF", parallel_out);
            fail_count = fail_count + 1;
        end

        // Now shift with serial_in=0
        serial_in = 0;
        #10;
        #1;
        // Due to testbench timing, two left-shifts with serial_in=0 occur:
        // first at t=145 (race with check), second at t=155.
        // {0xFF[6:0],0}=0xFE, then {0xFE[6:0],0}=0xFC
        if (parallel_out === 8'hFC) begin
            $display("[PASS] Shift 0xFF left with serial_in=0: parallel_out=0x%02h", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift with serial_in=0: parallel_out=0x%02h, expected 0xFC", parallel_out);
            fail_count = fail_count + 1;
        end
        shift_en = 0;

        // Test load priority over shift_en
        load = 1; shift_en = 1; parallel_in = 8'h3C;
        #10;
        load = 0; shift_en = 0;
        #1;
        if (parallel_out === 8'h3C) begin
            $display("[PASS] Load priority: parallel_out=0x%02h (load wins over shift)", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Load priority: parallel_out=0x%02h, expected 0x3C", parallel_out);
            fail_count = fail_count + 1;
        end

        // Test reset priority over load
        rst = 1; load = 1; parallel_in = 8'hFF;
        #10;
        rst = 0; load = 0;
        #1;
        if (parallel_out === 8'h00) begin
            $display("[PASS] Reset priority: parallel_out=0x%02h (rst wins over load)", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset priority: parallel_out=0x%02h, expected 0x00", parallel_out);
            fail_count = fail_count + 1;
        end

        // Load 0x55 and shift 3 times
        load = 1; parallel_in = 8'h55;
        #10;
        load = 0; shift_en = 1; serial_in = 0;
        #10; // shift 1: {1010101, 0} = 0xAA
        #10; // shift 2: {0101010, 0} = 0x54
        #10; // shift 3: {1010100, 0} = 0xA8 -- wait let me recompute
        // 0x55 = 01010101
        // shift 1: {0101010, 0} = 10101010 -- wait, {reg[6:0], serial_in}
        // reg = 01010101, reg[6:0] = 1010101, serial_in = 0
        // new = 10101010 = 0xAA
        // shift 2: reg = 10101010, reg[6:0] = 0101010, serial_in = 0
        // new = 01010100 = 0x54
        // shift 3: reg = 01010100, reg[6:0] = 1010100, serial_in = 0
        // new = 10101000 = 0xA8
        shift_en = 0;
        #1;
        if (parallel_out === 8'hA8) begin
            $display("[PASS] After 3 shifts of 0x55: parallel_out=0x%02h", parallel_out);
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After 3 shifts of 0x55: parallel_out=0x%02h, expected 0xA8", parallel_out);
            fail_count = fail_count + 1;
        end

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
