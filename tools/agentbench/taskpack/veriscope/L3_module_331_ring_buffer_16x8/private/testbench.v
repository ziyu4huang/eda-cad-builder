`timescale 1ns/1ps

module tb_ring_buffer_16x8;

    reg clk;
    reg rst;
    reg write_en;
    reg read_en;
    reg [7:0] data_in;
    wire [7:0] data_out;
    wire [4:0] count;
    wire full;
    wire empty;

    ring_buffer_16x8 uut (
        .clk(clk),
        .rst(rst),
        .write_en(write_en),
        .read_en(read_en),
        .data_in(data_in),
        .data_out(data_out),
        .count(count),
        .full(full),
        .empty(empty)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input [7:0] exp_data_out;
        input [4:0] exp_count;
        input exp_full;
        input exp_empty;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out === exp_data_out && count === exp_count &&
                full === exp_full && empty === exp_empty) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  data_out=%0d (exp %0d), count=%0d (exp %0d), full=%b (exp %b), empty=%b (exp %b)",
                         data_out, exp_data_out, count, exp_count, full, exp_full, empty, exp_empty);
            end
        end
    endtask

    initial begin
        $display("Testing 16-deep 8-bit Ring Buffer...");

        // Initialize
        rst = 1; write_en = 0; read_en = 0; data_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check(8'd0, 5'd0, 1'b0, 1'b1, "Reset state");

        // Release reset
        rst = 0;
        @(posedge clk); #1;
        check(8'd0, 5'd0, 1'b0, 1'b1, "After reset release");

        // Write 1 element
        write_en = 1; data_in = 8'hAA;
        @(posedge clk); #1;
        write_en = 0;
        check(8'd0, 5'd1, 1'b0, 1'b0, "Write 1 element count=1");

        // Read it back
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check(8'hAA, 5'd0, 1'b0, 1'b1, "Read back 0xAA count=0");

        // Read from empty - should not change anything
        read_en = 1;
        @(posedge clk); #1;
        read_en = 0;
        check(8'hAA, 5'd0, 1'b0, 1'b1, "Read from empty no change");

        // Write 16 elements to fill buffer
        for (i = 0; i < 16; i = i + 1) begin
            write_en = 1; data_in = i[7:0];
            @(posedge clk); #1;
        end
        write_en = 0;
        check(8'hAA, 5'd16, 1'b1, 1'b0, "Buffer full after 16 writes");

        // Write when full - should be ignored
        write_en = 1; data_in = 8'hFF;
        @(posedge clk); #1;
        write_en = 0;
        check(8'hAA, 5'd16, 1'b1, 1'b0, "Write when full ignored");

        // Read all 16 elements
        for (i = 0; i < 16; i = i + 1) begin
            read_en = 1;
            @(posedge clk); #1;
            if (data_out !== i[7:0]) begin
                fail_count = fail_count + 1;
                test_num = test_num + 1;
                $display("[FAIL] Test %0d: Read element %0d got %0d exp %0d",
                         test_num, i, data_out, i);
            end else begin
                pass_count = pass_count + 1;
                test_num = test_num + 1;
            end
        end
        read_en = 0;
        // After reading all 16, check empty
        @(posedge clk); #1; // let count update settle (already updated)
        // count should be 0 after last read
        // Actually the last read already happened, count should be 0
        check(8'd15, 5'd0, 1'b0, 1'b1, "Buffer empty after 16 reads");

        // Simultaneous read/write when buffer has data
        // First write 4 elements
        for (i = 0; i < 4; i = i + 1) begin
            write_en = 1; data_in = 8'd100 + i[7:0];
            @(posedge clk); #1;
        end
        write_en = 0;
        check(8'd15, 5'd4, 1'b0, 1'b0, "4 elements written count=4");

        // Simultaneous read and write
        write_en = 1; read_en = 1; data_in = 8'd200;
        @(posedge clk); #1;
        write_en = 0; read_en = 0;
        check(8'd100, 5'd4, 1'b0, 1'b0, "Simul R/W: read=100, count=4");

        // Another simultaneous
        write_en = 1; read_en = 1; data_in = 8'd201;
        @(posedge clk); #1;
        write_en = 0; read_en = 0;
        check(8'd101, 5'd4, 1'b0, 1'b0, "Simul R/W: read=101, count=4");

        // Drain remaining
        read_en = 1;
        @(posedge clk); #1;
        check(8'd102, 5'd3, 1'b0, 1'b0, "Drain: read=102 count=3");
        @(posedge clk); #1;
        check(8'd103, 5'd2, 1'b0, 1'b0, "Drain: read=103 count=2");
        @(posedge clk); #1;
        check(8'd200, 5'd1, 1'b0, 1'b0, "Drain: read=200 count=1");
        @(posedge clk); #1;
        check(8'd201, 5'd0, 1'b0, 1'b1, "Drain: read=201 count=0 empty");
        read_en = 0;

        // Test wrap-around: write 14 then read 14, write 8 more (wraps)
        for (i = 0; i < 14; i = i + 1) begin
            write_en = 1; data_in = 8'd50 + i[7:0];
            @(posedge clk); #1;
        end
        write_en = 0;
        for (i = 0; i < 14; i = i + 1) begin
            read_en = 1;
            @(posedge clk); #1;
        end
        read_en = 0;
        // Now ptrs are at offset 14 (mod 16). Write 8 more to wrap.
        for (i = 0; i < 8; i = i + 1) begin
            write_en = 1; data_in = 8'd70 + i[7:0];
            @(posedge clk); #1;
        end
        write_en = 0;
        check(8'd63, 5'd8, 1'b0, 1'b0, "Wrap: 8 items after wrap");

        // Read them back, should get 70..77
        for (i = 0; i < 8; i = i + 1) begin
            read_en = 1;
            @(posedge clk); #1;
            if (data_out !== (8'd70 + i[7:0])) begin
                fail_count = fail_count + 1;
                test_num = test_num + 1;
                $display("[FAIL] Test %0d: Wrap read %0d got %0d exp %0d",
                         test_num, i, data_out, 70 + i);
            end else begin
                pass_count = pass_count + 1;
                test_num = test_num + 1;
            end
        end
        read_en = 0;

        // Reset while buffer has data
        write_en = 1; data_in = 8'hDE;
        @(posedge clk); #1;
        write_en = 1; data_in = 8'hAD;
        @(posedge clk); #1;
        write_en = 0;
        rst = 1;
        @(posedge clk); #1;
        check(8'd0, 5'd0, 1'b0, 1'b1, "Reset clears buffer");
        rst = 0;
        @(posedge clk); #1;

        // Simultaneous R/W on empty buffer (only write should happen)
        write_en = 1; read_en = 1; data_in = 8'hBB;
        @(posedge clk); #1;
        write_en = 0; read_en = 0;
        check(8'd0, 5'd1, 1'b0, 1'b0, "Simul R/W on empty: only write, count=1");

        // Fill to full, then simultaneous R/W on full buffer (only read should happen)
        for (i = 0; i < 15; i = i + 1) begin
            write_en = 1; data_in = i[7:0];
            @(posedge clk); #1;
        end
        write_en = 0;
        // Now count = 16 (1 from before + 15 = 16)
        check(8'd0, 5'd16, 1'b1, 1'b0, "Buffer full count=16");

        write_en = 1; read_en = 1; data_in = 8'hCC;
        @(posedge clk); #1;
        write_en = 0; read_en = 0;
        // When full and both asserted: full blocks write, so only read happens
        // Actually: do_write = write_en && !full = 0, do_read = read_en && !empty = 1
        // So only read happens, count goes to 15
        check(8'hBB, 5'd15, 1'b0, 1'b0, "Simul R/W on full: only read, count=15");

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

    // Timeout
    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
