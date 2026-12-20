`timescale 1ns/1ps

module tb_cla_16bit;

    reg  [15:0] a, b;
    reg         cin;
    wire [15:0] sum;
    wire        cout;

    cla_16bit uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    reg [16:0] expected;

    task check;
        input [15:0] t_a, t_b;
        input        t_cin;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            a = t_a;
            b = t_b;
            cin = t_cin;
            #10;
            expected = {1'b0, t_a} + {1'b0, t_b} + {16'b0, t_cin};
            if (sum === expected[15:0] && cout === expected[16]) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - a=%h b=%h cin=%b sum=%h(exp %h) cout=%b(exp %b)",
                         test_num, test_desc, t_a, t_b, t_cin,
                         sum, expected[15:0], cout, expected[16]);
            end
        end
    endtask

    integer i;

    initial begin
        $display("Testing 16-Bit Carry-Lookahead Adder...");

        // Basic zero tests
        check(16'h0000, 16'h0000, 1'b0, "0+0+0");
        check(16'h0000, 16'h0000, 1'b1, "0+0+1");
        check(16'h0001, 16'h0000, 1'b0, "1+0");
        check(16'h0000, 16'h0001, 1'b0, "0+1");

        // Simple additions
        check(16'h0001, 16'h0001, 1'b0, "1+1");
        check(16'h00FF, 16'h0001, 1'b0, "FF+1");
        check(16'h0FFF, 16'h0001, 1'b0, "FFF+1");
        check(16'h1234, 16'h4321, 1'b0, "1234+4321");
        check(16'hAAAA, 16'h5555, 1'b0, "AAAA+5555");

        // Carry out cases
        check(16'hFFFF, 16'h0001, 1'b0, "FFFF+1 overflow");
        check(16'hFFFF, 16'hFFFF, 1'b0, "FFFF+FFFF");
        check(16'hFFFF, 16'hFFFF, 1'b1, "FFFF+FFFF+1");
        check(16'h8000, 16'h8000, 1'b0, "8000+8000 overflow");
        check(16'hFF00, 16'h0100, 1'b0, "FF00+0100 overflow");

        // With carry-in
        check(16'h00FF, 16'h0000, 1'b1, "FF+0+cin");
        check(16'h0FFF, 16'h0000, 1'b1, "FFF+0+cin");
        check(16'hFFFE, 16'h0001, 1'b1, "FFFE+1+cin overflow");
        check(16'hFFFF, 16'h0000, 1'b1, "FFFF+0+cin overflow");

        // Carry propagation across nibble boundaries
        check(16'h000F, 16'h0001, 1'b0, "carry across nibble 0-1");
        check(16'h00FF, 16'h0001, 1'b0, "carry across nibble 1-2");
        check(16'h0FFF, 16'h0001, 1'b0, "carry across nibble 2-3");
        check(16'hFFFF, 16'h0001, 1'b0, "carry across all nibbles");

        // Pattern tests
        check(16'h5555, 16'h5555, 1'b0, "5555+5555");
        check(16'hAAAA, 16'hAAAA, 1'b0, "AAAA+AAAA");
        check(16'h0F0F, 16'hF0F0, 1'b0, "0F0F+F0F0");
        check(16'hF0F0, 16'h0F0F, 1'b1, "F0F0+0F0F+cin");

        // Powers of 2
        check(16'h0001, 16'h0001, 1'b0, "2^0+2^0");
        check(16'h0010, 16'h0010, 1'b0, "2^4+2^4");
        check(16'h0100, 16'h0100, 1'b0, "2^8+2^8");
        check(16'h1000, 16'h1000, 1'b0, "2^12+2^12");
        check(16'h4000, 16'h4000, 1'b0, "2^14+2^14");
        check(16'h8000, 16'h8000, 1'b0, "2^15+2^15");

        // Random-like values
        check(16'hDEAD, 16'hBEEF, 1'b0, "DEAD+BEEF");
        check(16'hCAFE, 16'hBABE, 1'b0, "CAFE+BABE");
        check(16'h1111, 16'h2222, 1'b0, "1111+2222");
        check(16'h7FFF, 16'h7FFF, 1'b0, "7FFF+7FFF");
        check(16'h7FFF, 16'h7FFF, 1'b1, "7FFF+7FFF+cin");
        check(16'h0123, 16'h4567, 1'b0, "0123+4567");
        check(16'h89AB, 16'hCDEF, 1'b0, "89AB+CDEF");
        check(16'h89AB, 16'hCDEF, 1'b1, "89AB+CDEF+cin");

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
