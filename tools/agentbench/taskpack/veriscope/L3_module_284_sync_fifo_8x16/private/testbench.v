`timescale 1ns/1ps

module tb_sync_fifo_8x16;

    reg         clk;
    reg         rst;
    reg         wr_en, rd_en;
    reg  [15:0] din;
    wire [15:0] dout;
    wire        full, empty;
    wire [3:0]  count;

    sync_fifo_8x16 uut (
        .clk(clk), .rst(rst),
        .wr_en(wr_en), .rd_en(rd_en), .din(din),
        .dout(dout), .full(full), .empty(empty), .count(count)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task check_flags;
        input        exp_full, exp_empty;
        input [3:0]  exp_count;
        begin
            test_num = test_num + 1;
            if (full !== exp_full || empty !== exp_empty || count !== exp_count) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (flags): full=%b (exp %b) empty=%b (exp %b) count=%0d (exp %0d)",
                         test_num, full, exp_full, empty, exp_empty, count, exp_count);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_dout;
        input [15:0] exp;
        begin
            test_num = test_num + 1;
            if (dout !== exp) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (dout): dout=%h exp=%h", test_num, dout, exp);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task fifo_write;
        input [15:0] data;
        begin
            wr_en = 1; rd_en = 0; din = data;
            @(posedge clk); #1;
            wr_en = 0;
        end
    endtask

    task fifo_read;
        begin
            wr_en = 0; rd_en = 1;
            @(posedge clk); #1;
            rd_en = 0;
        end
    endtask

    task fifo_read_write;
        input [15:0] data;
        begin
            wr_en = 1; rd_en = 1; din = data;
            @(posedge clk); #1;
            wr_en = 0; rd_en = 0;
        end
    endtask

    initial begin
        $display("Testing Synchronous FIFO (8-deep, 16-bit)...");

        // Reset
        rst = 1; wr_en = 0; rd_en = 0; din = 0;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        // After reset: empty, not full, count=0
        check_flags(1'b0, 1'b1, 4'd0);

        // Write first entry
        fifo_write(16'h1111);
        check_flags(1'b0, 1'b0, 4'd1);

        // Write second entry
        fifo_write(16'h2222);
        check_flags(1'b0, 1'b0, 4'd2);

        // Write entries 3-7
        fifo_write(16'h3333);
        fifo_write(16'h4444);
        fifo_write(16'h5555);
        fifo_write(16'h6666);
        fifo_write(16'h7777);
        check_flags(1'b0, 1'b0, 4'd7);

        // Write 8th entry - should become full
        fifo_write(16'h8888);
        check_flags(1'b1, 1'b0, 4'd8);

        // Try to write when full - should be ignored
        fifo_write(16'h9999);
        check_flags(1'b1, 1'b0, 4'd8);

        // Read first entry (FIFO order: 1111, 2222, ...)
        fifo_read();
        check_dout(16'h1111);
        check_flags(1'b0, 1'b0, 4'd7);

        // Read second entry
        fifo_read();
        check_dout(16'h2222);
        check_flags(1'b0, 1'b0, 4'd6);

        // Read entries 3-7
        fifo_read();
        check_dout(16'h3333);
        fifo_read();
        check_dout(16'h4444);
        fifo_read();
        check_dout(16'h5555);
        fifo_read();
        check_dout(16'h6666);
        fifo_read();
        check_dout(16'h7777);
        check_flags(1'b0, 1'b0, 4'd1);

        // Read last entry
        fifo_read();
        check_dout(16'h8888);
        check_flags(1'b0, 1'b1, 4'd0);

        // Try to read when empty - should be ignored
        fifo_read();
        check_flags(1'b0, 1'b1, 4'd0);

        // Simultaneous read and write when empty: only write happens
        fifo_read_write(16'hAAAA);
        check_flags(1'b0, 1'b0, 4'd1);

        // Simultaneous read and write when not empty/full: count stays same
        fifo_read_write(16'hBBBB);
        check_dout(16'hAAAA);
        check_flags(1'b0, 1'b0, 4'd1);

        // Read the remaining entry
        fifo_read();
        check_dout(16'hBBBB);
        check_flags(1'b0, 1'b1, 4'd0);

        // Fill to full again and simultaneous R/W when full: only read happens
        fifo_write(16'hA001);
        fifo_write(16'hA002);
        fifo_write(16'hA003);
        fifo_write(16'hA004);
        fifo_write(16'hA005);
        fifo_write(16'hA006);
        fifo_write(16'hA007);
        fifo_write(16'hA008);
        check_flags(1'b1, 1'b0, 4'd8);

        // Simultaneous R/W when full: only read happens (write blocked by full)
        fifo_read_write(16'hF00D);
        check_dout(16'hA001);
        check_flags(1'b0, 1'b0, 4'd7);

        // Reset mid-operation
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check_flags(1'b0, 1'b1, 4'd0);

        // Verify FIFO works after reset
        fifo_write(16'hCAFE);
        fifo_write(16'hBABE);
        fifo_read();
        check_dout(16'hCAFE);
        fifo_read();
        check_dout(16'hBABE);
        check_flags(1'b0, 1'b1, 4'd0);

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
