`timescale 1ns/1ps

module tb_bit_count_serial;

    reg clk, rst, start;
    reg [7:0] data_in;
    wire [3:0] count;
    wire done;

    bit_count_serial uut(.clk(clk), .rst(rst), .start(start),
                          .data_in(data_in), .count(count), .done(done));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check_done;
        input [3:0] exp_count;
        input exp_done;
        input [255:0] msg;
        begin
            if (count === exp_count && done === exp_done) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: count=%0d(exp %0d) done=%b(exp %b)",
                         msg, count, exp_count, done, exp_done);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task run_count;
        input [7:0] test_data;
        input [3:0] exp_count;
        input [255:0] msg;
        begin
            // Assert start with data
            start = 1;
            data_in = test_data;
            #10; // Load cycle (IDLE -> COUNTING)
            start = 0;

            // 8 counting cycles
            #80;

            // DONE state: done=1
            #10;
            check_done(exp_count, 1'b1, msg);

            // Back to IDLE: done=0
            #10;
            check_done(exp_count, 1'b0, "done cleared after DONE state");
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; start = 0; data_in = 8'h00;
        #20;
        rst = 0;

        #10;
        check_done(4'd0, 1'b0, "initial: count=0, done=0 after reset");

        // ====== Test 1: All zeros (0x00) -> count=0 ======
        run_count(8'h00, 4'd0, "0x00: count=0 (no 1-bits)");

        // ====== Test 2: All ones (0xFF) -> count=8 ======
        run_count(8'hFF, 4'd8, "0xFF: count=8 (all 1-bits)");

        // ====== Test 3: 0xA5 = 10100101 -> count=4 ======
        run_count(8'hA5, 4'd4, "0xA5: count=4");

        // ====== Test 4: 0x01 = 00000001 -> count=1 ======
        run_count(8'h01, 4'd1, "0x01: count=1");

        // ====== Test 5: 0x80 = 10000000 -> count=1 ======
        run_count(8'h80, 4'd1, "0x80: count=1");

        // ====== Test 6: 0x0F = 00001111 -> count=4 ======
        run_count(8'h0F, 4'd4, "0x0F: count=4");

        // ====== Test 7: 0x55 = 01010101 -> count=4 ======
        run_count(8'h55, 4'd4, "0x55: count=4");

        // ====== Test 8: 0x7E = 01111110 -> count=6 ======
        run_count(8'h7E, 4'd6, "0x7E: count=6");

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
