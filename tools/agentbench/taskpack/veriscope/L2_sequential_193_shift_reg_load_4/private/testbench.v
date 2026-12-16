`timescale 1ns/1ps

module tb_shift_reg_load_4;

    reg clk, rst, load, shift_en, serial_in;
    reg [3:0] parallel_in;
    wire serial_out;
    wire [3:0] parallel_out;

    shift_reg_load_4 uut(
        .clk(clk), .rst(rst), .load(load), .shift_en(shift_en),
        .serial_in(serial_in), .parallel_in(parallel_in),
        .serial_out(serial_out), .parallel_out(parallel_out)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        // Reset
        rst = 1; load = 0; shift_en = 0; serial_in = 0; parallel_in = 4'b0000;
        #20;
        rst = 0;

        // After reset, register should be 0
        #10;
        if (parallel_out === 4'b0000 && serial_out === 1'b0) begin
            $display("[PASS] Register is 0 after reset");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After reset: parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        // Parallel load 4'b1010
        load = 1; parallel_in = 4'b1010;
        #10;
        load = 0;
        if (parallel_out === 4'b1010) begin
            $display("[PASS] Parallel load 1010 successful");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After load 1010: parallel_out=%b", parallel_out);
            fail_count = fail_count + 1;
        end

        // Check serial_out = LSB = 0
        if (serial_out === 1'b0) begin
            $display("[PASS] serial_out=0 (LSB of 1010)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] serial_out=%b, expected 0", serial_out);
            fail_count = fail_count + 1;
        end

        // Shift right with serial_in=0: 1010 -> 0101
        shift_en = 1; serial_in = 0;
        #10;
        if (parallel_out === 4'b0101 && serial_out === 1'b1) begin
            $display("[PASS] Shift 1: 1010 -> 0101, serial_out=0(prev LSB was 0, now LSB=1)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift 1: parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        // Shift right with serial_in=0: 0101 -> 0010
        serial_in = 0;
        #10;
        if (parallel_out === 4'b0010 && serial_out === 1'b0) begin
            $display("[PASS] Shift 2: 0101 -> 0010");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift 2: parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        // Shift right with serial_in=1: 0010 -> 1001
        serial_in = 1;
        #10;
        if (parallel_out === 4'b1001 && serial_out === 1'b1) begin
            $display("[PASS] Shift 3: 0010 -> 1001");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift 3: parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        // Shift right with serial_in=1: 1001 -> 1100
        serial_in = 1;
        #10;
        if (parallel_out === 4'b1100 && serial_out === 1'b0) begin
            $display("[PASS] Shift 4: 1001 -> 1100");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Shift 4: parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        shift_en = 0;

        // Hold: no shift, no load, value should stay
        #10;
        if (parallel_out === 4'b1100) begin
            $display("[PASS] Hold mode: register retains value");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Hold mode: parallel_out=%b, expected 1100", parallel_out);
            fail_count = fail_count + 1;
        end

        #10;
        if (parallel_out === 4'b1100) begin
            $display("[PASS] Hold mode: still retained after another cycle");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Hold mode: parallel_out=%b, expected 1100", parallel_out);
            fail_count = fail_count + 1;
        end

        // Load new value 4'b1111
        load = 1; parallel_in = 4'b1111;
        #10;
        load = 0;
        if (parallel_out === 4'b1111) begin
            $display("[PASS] Parallel load 1111 successful");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] After load 1111: parallel_out=%b", parallel_out);
            fail_count = fail_count + 1;
        end

        // Shift out all 1s with serial_in=0
        shift_en = 1; serial_in = 0;
        #10;
        if (parallel_out === 4'b0111 && serial_out === 1'b1) begin
            $display("[PASS] Shift from 1111: 0111, serial_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        #10;
        if (parallel_out === 4'b0011 && serial_out === 1'b1) begin
            $display("[PASS] Shift: 0011, serial_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        #10;
        if (parallel_out === 4'b0001 && serial_out === 1'b1) begin
            $display("[PASS] Shift: 0001, serial_out=1");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        #10;
        if (parallel_out === 4'b0000 && serial_out === 1'b0) begin
            $display("[PASS] Shift: 0000, serial_out=0 (all shifted out)");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] parallel_out=%b, serial_out=%b", parallel_out, serial_out);
            fail_count = fail_count + 1;
        end

        shift_en = 0;

        // Test load overrides shift_en
        load = 1; shift_en = 1; parallel_in = 4'b0110; serial_in = 1;
        #10;
        load = 0; shift_en = 0;
        if (parallel_out === 4'b0110) begin
            $display("[PASS] Load has priority over shift_en");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Load priority: parallel_out=%b, expected 0110", parallel_out);
            fail_count = fail_count + 1;
        end

        // Test reset overrides everything
        load = 1; shift_en = 1; parallel_in = 4'b1111; rst = 1;
        #10;
        rst = 0; load = 0; shift_en = 0;
        if (parallel_out === 4'b0000) begin
            $display("[PASS] Reset has highest priority");
            pass_count = pass_count + 1;
        end else begin
            $display("[FAIL] Reset priority: parallel_out=%b, expected 0000", parallel_out);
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
