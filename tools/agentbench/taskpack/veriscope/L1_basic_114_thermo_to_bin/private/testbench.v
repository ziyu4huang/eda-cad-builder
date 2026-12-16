`timescale 1ns/1ps

module tb_thermo_to_bin;
    reg [7:0] thermo;
    wire [3:0] bin_out;

    // Instantiate the module under test
    thermo_to_bin uut (
        .thermo(thermo),
        .bin_out(bin_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing thermo_to_bin...");

        // Test 1: 00000000 -> 0
        thermo = 8'b00000000; #10;
        if ((bin_out === 4'd0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: thermo=%b, expected bin_out=0, got bin_out=%0d", thermo, bin_out);
        end

        // Test 2: 00000001 -> 1
        thermo = 8'b00000001; #10;
        if ((bin_out === 4'd1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: thermo=%b, expected bin_out=1, got bin_out=%0d", thermo, bin_out);
        end

        // Test 3: 00000011 -> 2
        thermo = 8'b00000011; #10;
        if ((bin_out === 4'd2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: thermo=%b, expected bin_out=2, got bin_out=%0d", thermo, bin_out);
        end

        // Test 4: 00000111 -> 3
        thermo = 8'b00000111; #10;
        if ((bin_out === 4'd3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: thermo=%b, expected bin_out=3, got bin_out=%0d", thermo, bin_out);
        end

        // Test 5: 00001111 -> 4
        thermo = 8'b00001111; #10;
        if ((bin_out === 4'd4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: thermo=%b, expected bin_out=4, got bin_out=%0d", thermo, bin_out);
        end

        // Test 6: 00011111 -> 5
        thermo = 8'b00011111; #10;
        if ((bin_out === 4'd5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: thermo=%b, expected bin_out=5, got bin_out=%0d", thermo, bin_out);
        end

        // Test 7: 00111111 -> 6
        thermo = 8'b00111111; #10;
        if ((bin_out === 4'd6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: thermo=%b, expected bin_out=6, got bin_out=%0d", thermo, bin_out);
        end

        // Test 8: 01111111 -> 7
        thermo = 8'b01111111; #10;
        if ((bin_out === 4'd7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: thermo=%b, expected bin_out=7, got bin_out=%0d", thermo, bin_out);
        end

        // Test 9: 11111111 -> 8
        thermo = 8'b11111111; #10;
        if ((bin_out === 4'd8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9: thermo=%b, expected bin_out=8, got bin_out=%0d", thermo, bin_out);
        end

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
