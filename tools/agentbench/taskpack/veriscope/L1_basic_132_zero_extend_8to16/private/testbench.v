`timescale 1ns/1ps

module tb_zero_extend_8to16;
    reg [7:0] in_val;
    wire [15:0] out_val;

    zero_extend_8to16 uut (
        .in_val(in_val),
        .out_val(out_val)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [15:0] expected;
        begin
            if (out_val === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] in_val=%h -> out_val=%h", in_val, out_val);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] in_val=%h -> out_val=%h (expected %h)", in_val, out_val, expected);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit Zero Extend to 16-bit...");

        // Test 1: Zero input
        in_val = 8'h00; #10;
        check(16'h0000);

        // Test 2: One
        in_val = 8'h01; #10;
        check(16'h0001);

        // Test 3: Max positive (if viewed as signed)
        in_val = 8'h7F; #10;
        check(16'h007F);

        // Test 4: MSB set (128 unsigned, -128 signed)
        in_val = 8'h80; #10;
        check(16'h0080);

        // Test 5: All ones (255)
        in_val = 8'hFF; #10;
        check(16'h00FF);

        // Test 6: Alternating pattern 0xAA
        in_val = 8'hAA; #10;
        check(16'h00AA);

        // Test 7: Alternating pattern 0x55
        in_val = 8'h55; #10;
        check(16'h0055);

        // Test 8: Power of 2
        in_val = 8'h10; #10;
        check(16'h0010);

        // Test 9: Another power of 2
        in_val = 8'h40; #10;
        check(16'h0040);

        // Test 10: Small value
        in_val = 8'h02; #10;
        check(16'h0002);

        // Test 11: Upper nibble only
        in_val = 8'hF0; #10;
        check(16'h00F0);

        // Test 12: Lower nibble only
        in_val = 8'h0F; #10;
        check(16'h000F);

        // Test 13: Random-like value
        in_val = 8'hC3; #10;
        check(16'h00C3);

        // Test 14: Another value
        in_val = 8'h3C; #10;
        check(16'h003C);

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
