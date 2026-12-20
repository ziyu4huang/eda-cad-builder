`timescale 1ns/1ps

module tb_barrel_shift_reg;

    reg clk, rst;
    reg [7:0] data_in;
    reg load;
    reg [2:0] shift_amount;
    reg shift_en;
    wire [7:0] data_out;

    barrel_shift_reg uut(.clk(clk), .rst(rst), .data_in(data_in), .load(load),
                          .shift_amount(shift_amount), .shift_en(shift_en),
                          .data_out(data_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_val;
        input [255:0] msg;
        begin
            if (data_out === exp_val) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%b (exp %b)", msg, data_out, exp_val);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; load = 0; shift_en = 0; data_in = 8'd0; shift_amount = 3'd0;
        #20;
        rst = 0;
        #10;
        check(8'b00000000, "after reset: 0");

        // ====== Test 1: Load a value ======
        data_in = 8'b00000001; load = 1; shift_en = 0;
        #10;
        check(8'b00000001, "load 00000001");
        load = 0;

        // ====== Test 2: Shift left by 1 ======
        shift_en = 1; shift_amount = 3'd1;
        #10;
        check(8'b00000010, "shift left by 1: 00000010");

        // ====== Test 3: Shift left by 2 ======
        shift_amount = 3'd2;
        #10;
        check(8'b00001000, "shift left by 2: 00001000");

        // ====== Test 4: Shift left by 3 ======
        shift_amount = 3'd3;
        #10;
        check(8'b01000000, "shift left by 3: 01000000");

        // ====== Test 5: Shift left by 1 ======
        shift_amount = 3'd1;
        #10;
        check(8'b10000000, "shift left by 1: 10000000");

        // ====== Test 6: Shift out all bits ======
        shift_amount = 3'd1;
        #10;
        check(8'b00000000, "shift left by 1: shifted out, 00000000");

        // ====== Test 7: Load new value and shift by 0 ======
        data_in = 8'b10101010; load = 1;
        #10;
        check(8'b10101010, "load 10101010");
        load = 0;

        shift_amount = 3'd0;
        #10;
        check(8'b10101010, "shift by 0: no change");

        // ====== Test 8: Shift left by 4 ======
        shift_amount = 3'd4;
        #10;
        check(8'b10100000, "shift left by 4: 10100000");

        // ====== Test 9: Load and shift by 7 ======
        data_in = 8'b11111111; load = 1;
        #10;
        check(8'b11111111, "load 11111111");
        load = 0;

        shift_amount = 3'd7;
        #10;
        check(8'b10000000, "shift left by 7: 10000000");

        // ====== Test 10: Load priority over shift ======
        data_in = 8'b00110011; load = 1; shift_en = 1; shift_amount = 3'd4;
        #10;
        check(8'b00110011, "load priority: load=1 shift_en=1, result is loaded value");
        load = 0;

        // ====== Test 11: Shift disabled ======
        shift_en = 0; shift_amount = 3'd3;
        #10;
        check(8'b00110011, "shift_en=0: holds value");

        #10;
        check(8'b00110011, "shift_en=0: still holds");

        // ====== Test 12: Shift left by 5 ======
        shift_en = 1; shift_amount = 3'd5;
        #10;
        check(8'b01100000, "shift left by 5: 01100000");

        // ====== Test 13: Shift left by 6 ======
        data_in = 8'b00000011; load = 1;
        #10;
        check(8'b00000011, "load 00000011");
        load = 0;

        shift_amount = 3'd6;
        #10;
        check(8'b11000000, "shift left by 6: 11000000");

        // ====== Test 14: Reset mid-operation ======
        rst = 1;
        #10;
        rst = 0;
        check(8'b00000000, "reset mid-operation: 0");

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
