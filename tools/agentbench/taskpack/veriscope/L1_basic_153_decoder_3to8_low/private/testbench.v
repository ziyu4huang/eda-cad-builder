`timescale 1ns/1ps

module tb_decoder_3to8_low;
    reg [2:0] in_val;
    wire [7:0] out_val;

    // Instantiate the module under test
    decoder_3to8_low uut (
        .in_val(in_val),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing decoder_3to8_low...");

        // Test 1: in_val=0 -> out_val=11111110
        in_val = 3'd0; #10;
        if (out_val === 8'b11111110) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 1: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1: in_val=%0d out_val=%b (expected 11111110)", in_val, out_val);
        end

        // Test 2: in_val=1 -> out_val=11111101
        in_val = 3'd1; #10;
        if (out_val === 8'b11111101) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 2: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2: in_val=%0d out_val=%b (expected 11111101)", in_val, out_val);
        end

        // Test 3: in_val=2 -> out_val=11111011
        in_val = 3'd2; #10;
        if (out_val === 8'b11111011) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 3: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3: in_val=%0d out_val=%b (expected 11111011)", in_val, out_val);
        end

        // Test 4: in_val=3 -> out_val=11110111
        in_val = 3'd3; #10;
        if (out_val === 8'b11110111) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 4: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4: in_val=%0d out_val=%b (expected 11110111)", in_val, out_val);
        end

        // Test 5: in_val=4 -> out_val=11101111
        in_val = 3'd4; #10;
        if (out_val === 8'b11101111) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 5: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5: in_val=%0d out_val=%b (expected 11101111)", in_val, out_val);
        end

        // Test 6: in_val=5 -> out_val=11011111
        in_val = 3'd5; #10;
        if (out_val === 8'b11011111) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 6: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6: in_val=%0d out_val=%b (expected 11011111)", in_val, out_val);
        end

        // Test 7: in_val=6 -> out_val=10111111
        in_val = 3'd6; #10;
        if (out_val === 8'b10111111) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 7: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7: in_val=%0d out_val=%b (expected 10111111)", in_val, out_val);
        end

        // Test 8: in_val=7 -> out_val=01111111
        in_val = 3'd7; #10;
        if (out_val === 8'b01111111) begin
            pass_count = pass_count + 1;
            $display("[PASS] Test 8: in_val=%0d out_val=%b", in_val, out_val);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8: in_val=%0d out_val=%b (expected 01111111)", in_val, out_val);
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
