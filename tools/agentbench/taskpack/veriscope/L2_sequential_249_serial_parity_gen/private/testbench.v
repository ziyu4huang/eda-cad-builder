`timescale 1ns/1ps

module tb_serial_parity_gen;

    reg clk, rst;
    reg data_in, data_valid, frame_start;
    wire parity_out, parity_valid;

    serial_parity_gen uut(.clk(clk), .rst(rst), .data_in(data_in),
                           .data_valid(data_valid), .frame_start(frame_start),
                           .parity_out(parity_out), .parity_valid(parity_valid));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input exp_parity;
        input exp_valid;
        input [255:0] msg;
        begin
            if (parity_out === exp_parity && parity_valid === exp_valid) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: parity=%b (exp %b), valid=%b (exp %b)",
                         msg, parity_out, exp_parity, parity_valid, exp_valid);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; data_in = 0; data_valid = 0; frame_start = 0;
        #20;
        rst = 0;
        #10;
        check(1'b0, 1'b0, "after reset: parity=0, valid=0");

        // ====== Test 1: Start frame ======
        frame_start = 1;
        #10;
        frame_start = 0;
        check(1'b0, 1'b0, "frame_start: parity=0, valid=0");

        // ====== Test 2: Send bit 1 ======
        data_valid = 1; data_in = 1;
        #10;
        check(1'b1, 1'b1, "bit 1: parity=1, valid=1");

        // ====== Test 3: Send bit 0 ======
        data_in = 0;
        #10;
        check(1'b1, 1'b1, "bit 0: parity=1 (1^0=1), valid=1");

        // ====== Test 4: Send bit 1 ======
        data_in = 1;
        #10;
        check(1'b0, 1'b1, "bit 1: parity=0 (1^1=0), valid=1");

        // ====== Test 5: Send bit 1 ======
        data_in = 1;
        #10;
        check(1'b1, 1'b1, "bit 1: parity=1 (0^1=1), valid=1");

        // ====== Test 6: data_valid=0, hold ======
        data_valid = 0; data_in = 1;
        #10;
        check(1'b1, 1'b1, "data_valid=0: parity holds=1, valid=1");

        #10;
        check(1'b1, 1'b1, "data_valid=0: still holds");

        // ====== Test 7: Send bit 0 ======
        data_valid = 1; data_in = 0;
        #10;
        check(1'b1, 1'b1, "bit 0: parity=1 (1^0=1), valid=1");

        // ====== Test 8: Send bit 1 (parity -> 0) ======
        data_in = 1;
        #10;
        check(1'b0, 1'b1, "bit 1: parity=0 (1^1=0), valid=1");

        // ====== Test 9: Start new frame ======
        frame_start = 1; data_valid = 0;
        #10;
        frame_start = 0;
        check(1'b0, 1'b0, "new frame_start: parity=0, valid=0");

        // ====== Test 10: frame_start priority over data_valid ======
        frame_start = 1; data_valid = 1; data_in = 1;
        #10;
        frame_start = 0;
        check(1'b0, 1'b0, "frame_start priority: parity=0, valid=0 (data_in ignored)");

        // ====== Test 11: Send bits in new frame: 1,1,1 (parity=1) ======
        data_valid = 1; data_in = 1;
        #10;
        check(1'b1, 1'b1, "new frame bit 1: parity=1");

        data_in = 1;
        #10;
        check(1'b0, 1'b1, "new frame bit 1: parity=0");

        data_in = 1;
        #10;
        check(1'b1, 1'b1, "new frame bit 1: parity=1");

        // ====== Test 12: All zeros frame ======
        frame_start = 1; data_valid = 0;
        #10;
        frame_start = 0;
        check(1'b0, 1'b0, "frame_start for zero frame");

        data_valid = 1; data_in = 0;
        #10;
        check(1'b0, 1'b1, "zero bit: parity=0, valid=1");

        data_in = 0;
        #10;
        check(1'b0, 1'b1, "zero bit: parity=0, valid=1");

        data_in = 0;
        #10;
        check(1'b0, 1'b1, "zero bit: parity=0, valid=1");

        // ====== Test 13: Reset mid-frame ======
        data_in = 1;
        #10;
        check(1'b1, 1'b1, "bit 1: parity=1");

        rst = 1;
        #10;
        rst = 0;
        check(1'b0, 1'b0, "reset mid-frame: parity=0, valid=0");

        data_valid = 1; data_in = 1;
        #10;
        check(1'b1, 1'b1, "after reset bit 1: parity=1, valid=1");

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
