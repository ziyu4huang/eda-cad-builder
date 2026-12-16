`timescale 1ns/1ps

module tb_led_matrix_ctrl;

    reg clk, rst;
    reg [2:0] row_addr;
    reg [7:0] col_data;
    reg write_en;
    reg swap_buf;
    wire [7:0] row_select;
    wire [7:0] col_drive;
    wire frame_done;

    led_matrix_ctrl uut (
        .clk(clk), .rst(rst),
        .row_addr(row_addr), .col_data(col_data),
        .write_en(write_en), .swap_buf(swap_buf),
        .row_select(row_select), .col_drive(col_drive),
        .frame_done(frame_done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_row;
        input [7:0] exp_sel;
        input [7:0] exp_drive;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (row_select !== exp_sel || col_drive !== exp_drive) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - sel=%b(%b) drive=%h(%h)",
                         test_num, desc, row_select, exp_sel, col_drive, exp_drive);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_frame_done;
        input exp_fd;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (frame_done !== exp_fd) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - frame_done=%b(%b)",
                         test_num, desc, frame_done, exp_fd);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task write_back_buf;
        input [2:0] addr;
        input [7:0] data;
        begin
            row_addr = addr;
            col_data = data;
            write_en = 1;
            @(posedge clk); #1;
            write_en = 0;
        end
    endtask

    integer cyc;

    initial begin
        $display("Testing 8x8 LED Matrix Display Controller...");

        rst = 1; row_addr = 0; col_data = 0; write_en = 0; swap_buf = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Initial state - scan row 0, front buffer is all zeros
        // After reset, scan_row=0 was output, now scan_row advanced to 1
        // On the first post-reset clock, we see row_select for scan_row=0
        check_row(8'b00000001, 8'h00, "Init scan row 0");

        // Test 2: Scan advances each cycle (rows 1-7 then wrap)
        @(posedge clk); #1;
        check_row(8'b00000010, 8'h00, "Scan row 1");

        @(posedge clk); #1;
        check_row(8'b00000100, 8'h00, "Scan row 2");

        // Advance to row 7
        @(posedge clk); #1; // row 3
        @(posedge clk); #1; // row 4
        @(posedge clk); #1; // row 5
        @(posedge clk); #1; // row 6
        @(posedge clk); #1; // row 7
        check_row(8'b10000000, 8'h00, "Scan row 7");
        check_frame_done(1'b1, "Frame done at row 7");

        // Test 3: Wrap back to row 0
        @(posedge clk); #1;
        check_row(8'b00000001, 8'h00, "Scan wraps to row 0");
        check_frame_done(1'b0, "Frame done cleared");

        // Test 4: Write to back buffer (B), front is A (all zeros)
        write_back_buf(3'd0, 8'hFF);
        write_back_buf(3'd1, 8'hAA);
        write_back_buf(3'd2, 8'h55);
        write_back_buf(3'd3, 8'h0F);
        write_back_buf(3'd4, 8'hF0);
        write_back_buf(3'd5, 8'hCC);
        write_back_buf(3'd6, 8'h33);
        write_back_buf(3'd7, 8'h81);

        // Front buffer still all zeros, verify display is still zero
        // Wait for scan to reach row 0
        // Current scan position unknown, let's scan a full frame
        // and check that col_drive stays 0
        @(posedge clk); #1;
        // Check that col_drive is 0 (front buffer hasn't changed)
        test_num = test_num + 1;
        if (col_drive !== 8'h00) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Back buf write doesn't affect front - drive=%h(00)", test_num, col_drive);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 5: Swap buffers - B becomes front
        swap_buf = 1;
        @(posedge clk); #1;
        swap_buf = 0;

        // Now let's scan through and wait for row 0
        // We need to find where scan_row is currently
        // Let's run 8 cycles to complete at least one full frame and check
        // Wait until row_select = 00000001 (row 0)
        for (cyc = 0; cyc < 16; cyc = cyc + 1) begin
            @(posedge clk); #1;
            if (row_select == 8'b00000001) begin
                cyc = 16; // exit loop
            end
        end

        // Now we're at row 0
        check_row(8'b00000001, 8'hFF, "After swap row 0 data");

        @(posedge clk); #1;
        check_row(8'b00000010, 8'hAA, "After swap row 1 data");

        @(posedge clk); #1;
        check_row(8'b00000100, 8'h55, "After swap row 2 data");

        @(posedge clk); #1;
        check_row(8'b00001000, 8'h0F, "After swap row 3 data");

        @(posedge clk); #1;
        check_row(8'b00010000, 8'hF0, "After swap row 4 data");

        @(posedge clk); #1;
        check_row(8'b00100000, 8'hCC, "After swap row 5 data");

        @(posedge clk); #1;
        check_row(8'b01000000, 8'h33, "After swap row 6 data");

        @(posedge clk); #1;
        check_row(8'b10000000, 8'h81, "After swap row 7 data");

        // Test 6: Write to new back buffer (A, which was front before swap)
        write_back_buf(3'd0, 8'h11);
        write_back_buf(3'd1, 8'h22);

        // Swap again - A becomes front
        swap_buf = 1;
        @(posedge clk); #1;
        swap_buf = 0;

        // Find row 0
        for (cyc = 0; cyc < 16; cyc = cyc + 1) begin
            @(posedge clk); #1;
            if (row_select == 8'b00000001) begin
                cyc = 16;
            end
        end

        check_row(8'b00000001, 8'h11, "Second swap row 0");
        @(posedge clk); #1;
        check_row(8'b00000010, 8'h22, "Second swap row 1");

        // Test 7: Reset clears everything
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check_row(8'b00000001, 8'h00, "Reset clears display");
        check_frame_done(1'b0, "Reset clears frame_done");

        @(posedge clk); #1;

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
