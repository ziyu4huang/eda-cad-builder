`timescale 1ns/1ps

module tb_sync_fifo_4x8;

    reg clk, rst, wr_en, rd_en;
    reg [7:0] data_in;
    wire [7:0] data_out;
    wire full, empty;
    wire [2:0] count;

    sync_fifo_4x8 uut(.clk(clk), .rst(rst), .wr_en(wr_en), .rd_en(rd_en),
                       .data_in(data_in), .data_out(data_out),
                       .full(full), .empty(empty), .count(count));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check_flags;
        input exp_full;
        input exp_empty;
        input [2:0] exp_count;
        input [255:0] msg;
        begin
            if (full === exp_full && empty === exp_empty && count === exp_count) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: full=%b(exp %b) empty=%b(exp %b) count=%0d(exp %0d)",
                         msg, full, exp_full, empty, exp_empty, count, exp_count);
                fail_count = fail_count + 1;
            end
        end
    endtask

    task check_data;
        input [7:0] exp_data;
        input exp_full;
        input exp_empty;
        input [2:0] exp_count;
        input [255:0] msg;
        begin
            if (data_out === exp_data && full === exp_full && empty === exp_empty && count === exp_count) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%h(exp %h) full=%b(exp %b) empty=%b(exp %b) count=%0d(exp %0d)",
                         msg, data_out, exp_data, full, exp_full, empty, exp_empty, count, exp_count);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; wr_en = 0; rd_en = 0; data_in = 8'd0;
        #20;
        rst = 0;

        #10;
        check_flags(1'b0, 1'b1, 3'd0, "empty after reset");

        // ====== Test 1: Write 4 items to fill FIFO ======
        // Write item 1: 8'hAA
        wr_en = 1; data_in = 8'hAA;
        #10;
        wr_en = 0;
        check_data(8'hAA, 1'b0, 1'b0, 3'd1, "write 1: count=1, head=AA");

        // Write item 2: 8'hBB
        wr_en = 1; data_in = 8'hBB;
        #10;
        wr_en = 0;
        check_data(8'hAA, 1'b0, 1'b0, 3'd2, "write 2: count=2, head=AA");

        // Write item 3: 8'hCC
        wr_en = 1; data_in = 8'hCC;
        #10;
        wr_en = 0;
        check_data(8'hAA, 1'b0, 1'b0, 3'd3, "write 3: count=3, head=AA");

        // Write item 4: 8'hDD
        wr_en = 1; data_in = 8'hDD;
        #10;
        wr_en = 0;
        check_data(8'hAA, 1'b1, 1'b0, 3'd4, "write 4: count=4, FULL, head=AA");

        // ====== Test 2: Write to full FIFO (should be ignored) ======
        wr_en = 1; data_in = 8'hEE;
        #10;
        wr_en = 0;
        check_data(8'hAA, 1'b1, 1'b0, 3'd4, "write to full: ignored, count=4");

        // ====== Test 3: Read all 4 items in FIFO order ======
        // Read item 1: AA was at head, after read rd_ptr advances to BB
        rd_en = 1;
        #10;
        rd_en = 0;
        check_data(8'hBB, 1'b0, 1'b0, 3'd3, "read 1: head now BB, count=3");

        // Read item 2: BB at head, after read rd_ptr advances to CC
        rd_en = 1;
        #10;
        rd_en = 0;
        check_data(8'hCC, 1'b0, 1'b0, 3'd2, "read 2: head now CC, count=2");

        // Read item 3: CC at head, after read rd_ptr advances to DD
        rd_en = 1;
        #10;
        rd_en = 0;
        check_data(8'hDD, 1'b0, 1'b0, 3'd1, "read 3: head now DD, count=1");

        // Read item 4: DD at head, after read FIFO empty
        rd_en = 1;
        #10;
        rd_en = 0;
        check_flags(1'b0, 1'b1, 3'd0, "read 4: FIFO now empty, count=0");

        // ====== Test 4: Read from empty FIFO (should be ignored) ======
        rd_en = 1;
        #10;
        rd_en = 0;
        check_flags(1'b0, 1'b1, 3'd0, "read from empty: ignored, count=0");

        // ====== Test 5: Simultaneous read and write (not empty, not full) ======
        // First write one item
        wr_en = 1; data_in = 8'h11;
        #10;
        wr_en = 0;
        check_data(8'h11, 1'b0, 1'b0, 3'd1, "write 11: count=1, head=11");

        // Simultaneous read and write: read 11, write 22
        // Both do_read and do_write are true (not full, not empty)
        wr_en = 1; rd_en = 1; data_in = 8'h22;
        #10;
        wr_en = 0; rd_en = 0;
        // count stays 1 (read and write cancel), rd_ptr advanced, wr_ptr advanced
        // new head = 22 (written to new wr_ptr location, rd_ptr now points there)
        check_data(8'h22, 1'b0, 1'b0, 3'd1, "simul R/W: count=1, head=22");

        // Again: read 22, write 33
        wr_en = 1; rd_en = 1; data_in = 8'h33;
        #10;
        wr_en = 0; rd_en = 0;
        check_data(8'h33, 1'b0, 1'b0, 3'd1, "simul R/W: count=1, head=33");

        // ====== Test 6: Fill FIFO then read ======
        // Currently: count=1 (33 at head). Add 3 more to fill.
        wr_en = 1; data_in = 8'h44;
        #10;
        data_in = 8'h55;
        #10;
        data_in = 8'h66;
        #10;
        wr_en = 0;
        check_data(8'h33, 1'b1, 1'b0, 3'd4, "filled to 4: full, head=33");

        // Read one item from full FIFO
        rd_en = 1;
        #10;
        rd_en = 0;
        check_data(8'h44, 1'b0, 1'b0, 3'd3, "read from full: head=44, count=3");

        // Write one back
        wr_en = 1; data_in = 8'h77;
        #10;
        wr_en = 0;
        check_data(8'h44, 1'b1, 1'b0, 3'd4, "write 77: full again, head=44, count=4");

        // ====== Test 7: Simultaneous R/W when empty (only write should happen) ======
        // First drain the FIFO
        rd_en = 1;
        #10; #10; #10; #10;
        rd_en = 0;
        check_flags(1'b0, 1'b1, 3'd0, "drained FIFO: empty, count=0");

        // Simultaneous R/W on empty: write should succeed, read should be ignored
        wr_en = 1; rd_en = 1; data_in = 8'h88;
        #10;
        wr_en = 0; rd_en = 0;
        // do_write=1 (not full), do_read=0 (empty) -> count becomes 1
        check_data(8'h88, 1'b0, 1'b0, 3'd1, "simul R/W on empty: write only, count=1, head=88");

        // ====== Test 8: Reset in middle ======
        rst = 1;
        #10;
        rst = 0;
        check_flags(1'b0, 1'b1, 3'd0, "reset clears FIFO: count=0, empty");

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
