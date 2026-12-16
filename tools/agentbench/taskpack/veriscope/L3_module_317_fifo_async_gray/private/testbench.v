`timescale 1ns/1ps

module tb_async_fifo_gray_8x8;

    reg        wr_clk;
    reg        rd_clk;
    reg        rst;
    reg        wr_en;
    reg        rd_en;
    reg  [7:0] wr_data;
    wire [7:0] rd_data;
    wire       full;
    wire       empty;

    async_fifo_gray_8x8 uut (
        .wr_clk(wr_clk),
        .rd_clk(rd_clk),
        .rst(rst),
        .wr_en(wr_en),
        .rd_en(rd_en),
        .wr_data(wr_data),
        .rd_data(rd_data),
        .full(full),
        .empty(empty)
    );

    // Write clock: 100 MHz (10ns period)
    initial wr_clk = 0;
    always #5 wr_clk = ~wr_clk;

    // Read clock: 70 MHz (14ns period) - different frequency
    initial rd_clk = 0;
    always #7 rd_clk = ~rd_clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check_condition;
        input cond;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (cond) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
            end
        end
    endtask

    initial begin
        $display("Testing Asynchronous FIFO with Gray Code Pointers...");

        // Initialize
        rst = 1; wr_en = 0; rd_en = 0; wr_data = 8'd0;
        @(posedge wr_clk); @(posedge wr_clk);
        @(posedge rd_clk); @(posedge rd_clk);
        #1;
        rst = 0;

        // Wait for sync registers to settle
        @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk);
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        // Test 1: Empty after reset
        check_condition(empty === 1'b1, "FIFO should be empty after reset");

        // Test 2: Not full after reset
        check_condition(full === 1'b0, "FIFO should not be full after reset");

        // Test 3: Write one element
        @(posedge wr_clk);
        #1;
        wr_data = 8'hAA;
        wr_en = 1;
        @(posedge wr_clk);
        #1;
        wr_en = 0;

        // Wait for synchronization (need several cycles for gray code sync)
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        // Test 3: Not empty after write
        check_condition(empty === 1'b0, "FIFO not empty after write one element");

        // Test 4: Read the element back
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'hAA, "Read data should be 0xAA");

        // Read it out
        rd_en = 1;
        @(posedge rd_clk);
        #1;
        rd_en = 0;

        // Wait for sync
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        // Test 5: Empty after reading one element
        check_condition(empty === 1'b1, "FIFO empty after reading the only element");

        // Test 6-7: Write 8 elements to fill the FIFO
        for (i = 0; i < 8; i = i + 1) begin
            @(posedge wr_clk);
            #1;
            wr_data = i * 11;
            wr_en = 1;
        end
        @(posedge wr_clk);
        #1;
        wr_en = 0;

        // Wait for sync
        @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk);
        #1;

        // Test 6: Full after writing 8 elements
        check_condition(full === 1'b1, "FIFO full after writing 8 elements");

        // Test 7: Write should be blocked when full
        wr_data = 8'hFF;
        wr_en = 1;
        @(posedge wr_clk);
        #1;
        wr_en = 0;
        check_condition(full === 1'b1, "FIFO still full (write blocked)");

        // Test 8-15: Read all 8 elements in order
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd0, "First read should be 0");
        rd_en = 1;
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd11, "Second read should be 11");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd22, "Third read should be 22");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd33, "Fourth read should be 33");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd44, "Fifth read should be 44");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd55, "Sixth read should be 55");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd66, "Seventh read should be 66");
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'd77, "Eighth read should be 77");
        @(posedge rd_clk);
        #1;
        rd_en = 0;

        // Wait for sync
        @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk);
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        // Test 16: Empty after reading all
        check_condition(empty === 1'b1, "FIFO empty after reading all elements");

        // Test 17: Full flag should clear after reads
        check_condition(full === 1'b0, "FIFO not full after reading all");

        // Test 18: Write and read interleaved
        // Write 3 elements
        @(posedge wr_clk);
        #1;
        wr_data = 8'hDE; wr_en = 1;
        @(posedge wr_clk);
        #1;
        wr_data = 8'hAD;
        @(posedge wr_clk);
        #1;
        wr_data = 8'hBE;
        @(posedge wr_clk);
        #1;
        wr_en = 0;

        // Wait for sync
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        // Read first
        check_condition(rd_data === 8'hDE, "Interleaved: first = 0xDE");
        rd_en = 1;
        @(posedge rd_clk);
        #1;
        check_condition(rd_data === 8'hAD, "Interleaved: second = 0xAD");
        @(posedge rd_clk);
        #1;
        rd_en = 0;

        // Test 20: Reset in the middle
        rst = 1;
        @(posedge wr_clk); @(posedge wr_clk);
        @(posedge rd_clk); @(posedge rd_clk);
        #1;
        rst = 0;
        @(posedge wr_clk); @(posedge wr_clk); @(posedge wr_clk);
        @(posedge rd_clk); @(posedge rd_clk); @(posedge rd_clk);
        #1;

        check_condition(empty === 1'b1, "FIFO empty after mid-reset");
        check_condition(full === 1'b0, "FIFO not full after mid-reset");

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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
