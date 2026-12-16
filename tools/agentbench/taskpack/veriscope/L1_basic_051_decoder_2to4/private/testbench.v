`timescale 1ns/1ps

module tb_decoder_2to4;
    reg [1:0] in;
    wire [3:0] out;

    // Instantiate the module under test
    decoder_2to4 uut (

        .in(in),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing decoder_2to4...");

        // Test 1
        in = 2'h0; #10;
        if ((out === 4'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 2'h1; #10;
        if ((out === 4'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 2'h2; #10;
        if ((out === 4'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 2'h3; #10;
        if ((out === 4'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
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
