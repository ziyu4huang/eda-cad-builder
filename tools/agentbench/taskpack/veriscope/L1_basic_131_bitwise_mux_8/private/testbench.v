`timescale 1ns/1ps

module tb_bitwise_mux_8;
    reg [7:0] a, b, sel;
    wire [7:0] result;

    bitwise_mux_8 uut (
        .a(a),
        .b(b),
        .sel(sel),
        .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    reg [7:0] expected;

    task check;
        input [7:0] exp;
        begin
            if (result === exp) begin
                pass_count = pass_count + 1;
                $display("[PASS] a=%h b=%h sel=%h -> result=%h", a, b, sel, result);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] a=%h b=%h sel=%h -> result=%h (expected %h)", a, b, sel, result, exp);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Bitwise Multiplexer...");

        // Test 1: sel=0x00, all from a
        a = 8'hA5; b = 8'h5A; sel = 8'h00; #10;
        check(8'hA5);

        // Test 2: sel=0xFF, all from b
        a = 8'hA5; b = 8'h5A; sel = 8'hFF; #10;
        check(8'h5A);

        // Test 3: sel=0xF0, upper from b, lower from a
        a = 8'h0F; b = 8'hF0; sel = 8'hF0; #10;
        check(8'hFF);

        // Test 4: sel=0x0F, lower from b, upper from a
        a = 8'hF0; b = 8'h0F; sel = 8'h0F; #10;
        check(8'hFF);

        // Test 5: sel=0xAA, alternating bits
        a = 8'hFF; b = 8'h00; sel = 8'hAA; #10;
        check(8'h55);

        // Test 6: sel=0x55, alternating bits (complement)
        a = 8'hFF; b = 8'h00; sel = 8'h55; #10;
        check(8'hAA);

        // Test 7: both inputs same, any sel
        a = 8'hCC; b = 8'hCC; sel = 8'h37; #10;
        check(8'hCC);

        // Test 8: a=0x00, b=0xFF, sel=0xF0
        a = 8'h00; b = 8'hFF; sel = 8'hF0; #10;
        check(8'hF0);

        // Test 9: a=0xFF, b=0x00, sel=0xF0
        a = 8'hFF; b = 8'h00; sel = 8'hF0; #10;
        check(8'h0F);

        // Test 10: single bit select
        a = 8'h00; b = 8'hFF; sel = 8'h01; #10;
        check(8'h01);

        // Test 11: single bit select (bit 7)
        a = 8'h00; b = 8'hFF; sel = 8'h80; #10;
        check(8'h80);

        // Test 12: a=0x12, b=0x34, sel=0x0F
        a = 8'h12; b = 8'h34; sel = 8'h0F; #10;
        check(8'h14);

        // Test 13: a=0xAB, b=0xCD, sel=0xF0
        a = 8'hAB; b = 8'hCD; sel = 8'hF0; #10;
        check(8'hCB);

        // Test 14: all zeros
        a = 8'h00; b = 8'h00; sel = 8'hFF; #10;
        check(8'h00);

        // Test 15: all ones
        a = 8'hFF; b = 8'hFF; sel = 8'h00; #10;
        check(8'hFF);

        // Test 16: sel=0x81, select bits 7 and 0 from b
        a = 8'h55; b = 8'hAA; sel = 8'h81; #10;
        check(8'hD4);

        // Test 17: complex pattern
        a = 8'hDE; b = 8'hAD; sel = 8'h3C; #10;
        expected = (8'hDE & ~8'h3C) | (8'hAD & 8'h3C);
        check(expected);

        // Test 18: another complex pattern
        a = 8'h96; b = 8'h69; sel = 8'hC3; #10;
        expected = (8'h96 & ~8'hC3) | (8'h69 & 8'hC3);
        check(expected);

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
