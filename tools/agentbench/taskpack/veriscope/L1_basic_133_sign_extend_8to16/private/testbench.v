`timescale 1ns/1ps

module tb_sign_extend_8to16;
    reg [7:0] in_val;
    wire [15:0] out_val;

    sign_extend_8to16 uut (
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
        $display("Testing 8-bit Sign Extend to 16-bit...");

        // Test 1: Zero
        in_val = 8'h00; #10;
        check(16'h0000);

        // Test 2: Positive one
        in_val = 8'h01; #10;
        check(16'h0001);

        // Test 3: Positive max (127)
        in_val = 8'h7F; #10;
        check(16'h007F);

        // Test 4: Negative max (-128)
        in_val = 8'h80; #10;
        check(16'hFF80);

        // Test 5: -1 (0xFF)
        in_val = 8'hFF; #10;
        check(16'hFFFF);

        // Test 6: -2 (0xFE)
        in_val = 8'hFE; #10;
        check(16'hFFFE);

        // Test 7: +2
        in_val = 8'h02; #10;
        check(16'h0002);

        // Test 8: +64
        in_val = 8'h40; #10;
        check(16'h0040);

        // Test 9: -64 (0xC0)
        in_val = 8'hC0; #10;
        check(16'hFFC0);

        // Test 10: +85 (0x55)
        in_val = 8'h55; #10;
        check(16'h0055);

        // Test 11: -86 (0xAA)
        in_val = 8'hAA; #10;
        check(16'hFFAA);

        // Test 12: -127 (0x81)
        in_val = 8'h81; #10;
        check(16'hFF81);

        // Test 13: +126 (0x7E)
        in_val = 8'h7E; #10;
        check(16'h007E);

        // Test 14: -16 (0xF0)
        in_val = 8'hF0; #10;
        check(16'hFFF0);

        // Test 15: +15 (0x0F)
        in_val = 8'h0F; #10;
        check(16'h000F);

        // Test 16: -51 (0xCD)
        in_val = 8'hCD; #10;
        check(16'hFFCD);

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
