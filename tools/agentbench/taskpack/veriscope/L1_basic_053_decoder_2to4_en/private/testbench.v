`timescale 1ns/1ps

module tb_decoder_2to4_en;
    reg [1:0] in;
    reg en;
    wire [3:0] out;

    // Instantiate the module under test
    decoder_2to4_en uut (

        .in(in),
        .en(en),
        .out(out)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing decoder_2to4_en...");

        // Test 1
        in = 2'h0; en = 1'b0; #10;
        if ((out === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 2'h1; en = 1'b0; #10;
        if ((out === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 2'h2; en = 1'b0; #10;
        if ((out === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 2'h3; en = 1'b0; #10;
        if ((out === 4'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in = 2'h0; en = 1'b1; #10;
        if ((out === 4'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in = 2'h1; en = 1'b1; #10;
        if ((out === 4'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in = 2'h2; en = 1'b1; #10;
        if ((out === 4'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in = 2'h3; en = 1'b1; #10;
        if ((out === 4'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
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
