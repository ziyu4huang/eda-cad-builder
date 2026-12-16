`timescale 1ns/1ps

module tb_barrel_shifter_16;

    reg  [15:0] data;
    reg  [3:0]  shamt;
    reg         dir, arith;
    wire [15:0] result;

    barrel_shifter_16 uut (
        .data(data), .shamt(shamt), .dir(dir), .arith(arith), .result(result)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task check;
        input [15:0] tdata;
        input [3:0]  tshamt;
        input        tdir, tarith;
        input [15:0] exp;
        begin
            test_num = test_num + 1;
            data = tdata; shamt = tshamt; dir = tdir; arith = tarith;
            #10;
            if (result !== exp) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: data=%h shamt=%0d dir=%b arith=%b | result=%h exp=%h",
                         test_num, tdata, tshamt, tdir, tarith, result, exp);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 16-bit Barrel Shifter...");

        // ============ Logical Left Shift (dir=0, arith=0) ============
        check(16'h0001, 4'd0,  1'b0, 1'b0, 16'h0001); // no shift
        check(16'h0001, 4'd1,  1'b0, 1'b0, 16'h0002); // shift 1
        check(16'h0001, 4'd4,  1'b0, 1'b0, 16'h0010); // shift 4
        check(16'h0001, 4'd8,  1'b0, 1'b0, 16'h0100); // shift 8
        check(16'h0001, 4'd15, 1'b0, 1'b0, 16'h8000); // shift 15
        check(16'hFFFF, 4'd4,  1'b0, 1'b0, 16'hFFF0); // all ones shift 4
        check(16'hA5A5, 4'd1,  1'b0, 1'b0, 16'h4B4A); // pattern shift 1

        // ============ Arithmetic Left Shift (dir=0, arith=1) - same as logical left ============
        check(16'h0001, 4'd4,  1'b0, 1'b1, 16'h0010);
        check(16'h8001, 4'd1,  1'b0, 1'b1, 16'h0002);
        check(16'hFFFF, 4'd8,  1'b0, 1'b1, 16'hFF00);

        // ============ Logical Right Shift (dir=1, arith=0) ============
        check(16'h8000, 4'd0,  1'b1, 1'b0, 16'h8000); // no shift
        check(16'h8000, 4'd1,  1'b1, 1'b0, 16'h4000); // shift 1
        check(16'h8000, 4'd4,  1'b1, 1'b0, 16'h0800); // shift 4
        check(16'h8000, 4'd8,  1'b1, 1'b0, 16'h0080); // shift 8
        check(16'h8000, 4'd15, 1'b1, 1'b0, 16'h0001); // shift 15
        check(16'hFFFF, 4'd4,  1'b1, 1'b0, 16'h0FFF); // all ones shift 4
        check(16'hA5A5, 4'd1,  1'b1, 1'b0, 16'h52D2); // pattern shift 1
        check(16'h0001, 4'd1,  1'b1, 1'b0, 16'h0000); // shift out last bit

        // ============ Arithmetic Right Shift (dir=1, arith=1) ============
        // Positive number (MSB=0): same as logical right
        check(16'h7FFF, 4'd1,  1'b1, 1'b1, 16'h3FFF);
        check(16'h7FFF, 4'd4,  1'b1, 1'b1, 16'h07FF);
        check(16'h0100, 4'd8,  1'b1, 1'b1, 16'h0001);

        // Negative number (MSB=1): fill with 1s
        check(16'h8000, 4'd1,  1'b1, 1'b1, 16'hC000); // shift 1, fill with sign
        check(16'h8000, 4'd4,  1'b1, 1'b1, 16'hF800); // shift 4
        check(16'h8000, 4'd8,  1'b1, 1'b1, 16'hFF80); // shift 8
        check(16'h8000, 4'd15, 1'b1, 1'b1, 16'hFFFF); // shift 15, all sign bits
        check(16'hFFFF, 4'd4,  1'b1, 1'b1, 16'hFFFF); // all ones stays all ones
        check(16'hFFF0, 4'd4,  1'b1, 1'b1, 16'hFFFF); // -16 >> 4 = -1
        check(16'hFF00, 4'd8,  1'b1, 1'b1, 16'hFFFF); // -256 >> 8 = -1
        check(16'hA5A5, 4'd1,  1'b1, 1'b1, 16'hD2D2); // negative pattern shift 1

        // ============ Edge cases ============
        check(16'h0000, 4'd0,  1'b0, 1'b0, 16'h0000); // zero, no shift
        check(16'h0000, 4'd15, 1'b1, 1'b1, 16'h0000); // zero, max shift
        check(16'hFFFF, 4'd0,  1'b1, 1'b1, 16'hFFFF); // all ones, no shift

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
