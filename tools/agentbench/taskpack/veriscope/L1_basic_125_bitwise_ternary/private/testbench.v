`timescale 1ns/1ps

module tb_bitwise_ternary;
    reg [7:0] a, b, c;
    reg [15:0] sel;
    wire [7:0] result;

    bitwise_ternary uut (.a(a), .b(b), .c(c), .sel(sel), .result(result));

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] ta, tb, tc;
        input [15:0] tsel;
        input [7:0] exp;
        begin
            test_num = test_num + 1;
            a = ta; b = tb; c = tc; sel = tsel; #10;
            if (result === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: a=%h b=%h c=%h sel=%h result=%h exp=%h",
                         test_num, ta, tb, tc, tsel, result, exp);
            end
        end
    endtask

    initial begin
        $display("Testing Bitwise Ternary Select...");

        // All select a (sel=0x0000)
        check(8'hFF, 8'h00, 8'hAA, 16'h0000, 8'hFF);
        check(8'hA5, 8'h5A, 8'hCC, 16'h0000, 8'hA5);

        // All select b (sel=0x5555, each 2-bit field = 01)
        check(8'hFF, 8'h00, 8'hAA, 16'h5555, 8'h00);
        check(8'hA5, 8'h5A, 8'hCC, 16'h5555, 8'h5A);

        // All select c (sel=0xAAAA, each 2-bit field = 10)
        check(8'hFF, 8'h00, 8'hAA, 16'hAAAA, 8'hAA);
        check(8'hA5, 8'h5A, 8'hCC, 16'hAAAA, 8'hCC);

        // All select default=0 (sel=0xFFFF, each 2-bit field = 11)
        check(8'hFF, 8'hFF, 8'hFF, 16'hFFFF, 8'h00);

        // Mixed: lower nibble from a (00), upper nibble from b (01)
        // sel bits: bit0-3 sel=00, bit4-7 sel=01
        // sel = 00_00_00_00_01_01_01_01 = {01,01,01,01,00,00,00,00}
        // = 16'b01_01_01_01_00_00_00_00 = 16'h5500
        check(8'hF0, 8'h0F, 8'hAA, 16'h5500, 8'h00);
        // a lower=0x0, b upper=0x0, so result = 0x00

        // a=0xFF, b=0xFF: lower from a=0xF, upper from b=0xF → result=0xFF
        check(8'hFF, 8'hFF, 8'h00, 16'h5500, 8'hFF);

        // Alternating: even bits from a, odd bits from b
        // bit0: sel=00(a), bit1: sel=01(b), bit2: sel=00(a), bit3: sel=01(b)...
        // sel = 01_00_01_00_01_00_01_00 = 16'h4444
        check(8'hFF, 8'hFF, 8'h00, 16'h4444, 8'hFF);
        // a=0xAA(10101010), b=0x55(01010101), sel=0x4444
        // even bits from a: a[0]=0, a[2]=0, a[4]=0, a[6]=0
        // odd bits from b: b[1]=0, b[3]=0, b[5]=0, b[7]=0
        // result = 0x00
        check(8'hAA, 8'h55, 8'h00, 16'h4444, 8'h00);

        // Single bit from c, rest from a
        // bit 3 from c (sel[7:6]=10), rest from a (00)
        // sel = 00_00_00_00_10_00_00_00 = 16'h0080
        check(8'hFF, 8'h00, 8'h00, 16'h0080, 8'hF7);  // c[3]=0, so bit3=0, rest from a=1

        check(8'h00, 8'h00, 8'hFF, 16'h0080, 8'h08);  // c[3]=1, so bit3=1, rest from a=0

        // All zeros regardless of input
        check(8'h00, 8'h00, 8'h00, 16'h0000, 8'h00);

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
