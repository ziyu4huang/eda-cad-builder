`timescale 1ns/1ps

module tb_alu_16bit_flags;

    reg         clk;
    reg  [15:0] a, b;
    reg  [3:0]  op;
    wire [15:0] result;
    wire        zero, carry, negative, overflow;

    alu_16bit_flags uut (
        .clk(clk), .a(a), .b(b), .op(op),
        .result(result), .zero(zero), .carry(carry),
        .negative(negative), .overflow(overflow)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task check;
        input [15:0] ta, tb;
        input [3:0]  top;
        input [15:0] exp_result;
        input        exp_zero, exp_carry, exp_negative, exp_overflow;
        begin
            test_num = test_num + 1;
            a = ta; b = tb; op = top;
            #10;
            if (result !== exp_result || zero !== exp_zero ||
                carry !== exp_carry || negative !== exp_negative ||
                overflow !== exp_overflow) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: op=%0d a=%h b=%h | result=%h z=%b c=%b n=%b v=%b | exp result=%h z=%b c=%b n=%b v=%b",
                         test_num, top, ta, tb, result, zero, carry, negative, overflow,
                         exp_result, exp_zero, exp_carry, exp_negative, exp_overflow);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit ALU with Flags...");

        // ===================== ADD (op=0) =====================
        // Simple add
        check(16'h0001, 16'h0002, 4'd0, 16'h0003, 1'b0, 1'b0, 1'b0, 1'b0);
        // Add to zero
        check(16'h0000, 16'h0000, 4'd0, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        // Carry out (unsigned overflow)
        check(16'hFFFF, 16'h0001, 4'd0, 16'h0000, 1'b1, 1'b1, 1'b0, 1'b0);
        // Carry + non-zero
        check(16'hFFFF, 16'h0002, 4'd0, 16'h0001, 1'b0, 1'b1, 1'b0, 1'b0);
        // Signed overflow: positive + positive = negative
        check(16'h7FFF, 16'h0001, 4'd0, 16'h8000, 1'b0, 1'b0, 1'b1, 1'b1);
        // Signed overflow: negative + negative = positive
        check(16'h8000, 16'h8000, 4'd0, 16'h0000, 1'b1, 1'b1, 1'b0, 1'b1);
        // No signed overflow: positive + negative
        check(16'h7FFF, 16'hFFFF, 4'd0, 16'h7FFE, 1'b0, 1'b1, 1'b0, 1'b0);
        // Large values no overflow
        check(16'h1234, 16'h4321, 4'd0, 16'h5555, 1'b0, 1'b0, 1'b0, 1'b0);

        // ===================== SUB (op=1) =====================
        // Simple sub
        check(16'h0005, 16'h0003, 4'd1, 16'h0002, 1'b0, 1'b0, 1'b0, 1'b0);
        // Sub equal = zero
        check(16'h1234, 16'h1234, 4'd1, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        // Borrow (a < b unsigned)
        check(16'h0000, 16'h0001, 4'd1, 16'hFFFF, 1'b0, 1'b1, 1'b1, 1'b0);
        // Signed overflow: positive - negative = negative (impossible with these values?)
        // 0x7FFF - 0xFFFF = 0x7FFF - (-1) = 0x8000. overflow because pos - neg = neg
        check(16'h7FFF, 16'hFFFF, 4'd1, 16'h8000, 1'b0, 1'b1, 1'b1, 1'b1);
        // Signed overflow: negative - positive = positive
        // 0x8000 - 0x0001 = 0x7FFF. overflow because neg - pos = pos
        check(16'h8000, 16'h0001, 4'd1, 16'h7FFF, 1'b0, 1'b0, 1'b0, 1'b1);
        // No overflow
        check(16'hFFFF, 16'h7FFF, 4'd1, 16'h8000, 1'b0, 1'b0, 1'b1, 1'b0);

        // ===================== AND (op=2) =====================
        check(16'hFF00, 16'h0FF0, 4'd2, 16'h0F00, 1'b0, 1'b0, 1'b0, 1'b0);
        check(16'hAAAA, 16'h5555, 4'd2, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'hFFFF, 16'hFFFF, 4'd2, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);

        // ===================== OR (op=3) =====================
        check(16'hFF00, 16'h00FF, 4'd3, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'h0000, 16'h0000, 4'd3, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'hA0A0, 16'h0505, 4'd3, 16'hA5A5, 1'b0, 1'b0, 1'b1, 1'b0);

        // ===================== XOR (op=4) =====================
        check(16'hFFFF, 16'hFFFF, 4'd4, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'hAAAA, 16'h5555, 4'd4, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'h1234, 16'h0000, 4'd4, 16'h1234, 1'b0, 1'b0, 1'b0, 1'b0);

        // ===================== NOT (op=5) =====================
        check(16'h0000, 16'h0000, 4'd5, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'hFFFF, 16'h0000, 4'd5, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'hA5A5, 16'h0000, 4'd5, 16'h5A5A, 1'b0, 1'b0, 1'b0, 1'b0);

        // ===================== SHL (op=6) =====================
        check(16'h0001, 16'h0004, 4'd6, 16'h0010, 1'b0, 1'b0, 1'b0, 1'b0);
        check(16'h0001, 16'h000F, 4'd6, 16'h8000, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'hFFFF, 16'h0000, 4'd6, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'h8001, 16'h0001, 4'd6, 16'h0002, 1'b0, 1'b0, 1'b0, 1'b0);

        // ===================== SHR (op=7) =====================
        check(16'h8000, 16'h0004, 4'd7, 16'h0800, 1'b0, 1'b0, 1'b0, 1'b0);
        check(16'h8000, 16'h000F, 4'd7, 16'h0001, 1'b0, 1'b0, 1'b0, 1'b0);
        check(16'hFFFF, 16'h0000, 4'd7, 16'hFFFF, 1'b0, 1'b0, 1'b1, 1'b0);
        check(16'h0001, 16'h0001, 4'd7, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);

        // ===================== CMP (op=8) =====================
        // CMP behaves like SUB for result and flags
        check(16'h0005, 16'h0005, 4'd8, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'h0003, 16'h0005, 4'd8, 16'hFFFE, 1'b0, 1'b1, 1'b1, 1'b0);
        check(16'h7FFF, 16'hFFFF, 4'd8, 16'h8000, 1'b0, 1'b1, 1'b1, 1'b1);

        // ===================== DEFAULT =====================
        check(16'hFFFF, 16'hFFFF, 4'd9,  16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);
        check(16'hFFFF, 16'hFFFF, 4'd15, 16'h0000, 1'b1, 1'b0, 1'b0, 1'b0);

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
