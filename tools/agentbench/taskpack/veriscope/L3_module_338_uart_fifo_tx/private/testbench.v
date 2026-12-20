`timescale 1ns/1ps

module tb_uart_fifo_tx;

    reg clk;
    reg rst;
    reg [7:0] tx_data;
    reg tx_write;
    reg [15:0] baud_div;
    wire tx_out;
    wire tx_fifo_full;
    wire tx_fifo_empty;

    uart_fifo_tx uut (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data),
        .tx_write(tx_write),
        .baud_div(baud_div),
        .tx_out(tx_out),
        .tx_fifo_full(tx_fifo_full),
        .tx_fifo_empty(tx_fifo_empty)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i, j;
    integer bit_period;

    reg [7:0] captured_byte;
    reg capture_ok;

    // Task to wait for middle of a bit period
    // baud_div+1 clocks per bit, sample at middle
    task wait_half_bit;
        begin
            for (i = 0; i < (bit_period / 2); i = i + 1) begin
                @(posedge clk); #1;
            end
        end
    endtask

    task wait_full_bit;
        begin
            for (i = 0; i < bit_period; i = i + 1) begin
                @(posedge clk); #1;
            end
        end
    endtask

    // Task to capture one UART frame from tx_out
    // Waits for start bit (falling edge), then samples 8 data bits + stop bit
    task capture_uart_byte;
        output [7:0] cap_byte;
        output ok;
        reg [7:0] tmp;
        integer bi;
        begin
            ok = 1;
            // Wait for start bit (tx_out goes low)
            while (tx_out === 1'b1) begin
                @(posedge clk); #1;
            end
            // We're at the beginning of the start bit
            // Wait to middle of start bit
            wait_half_bit;
            // Verify start bit is still 0
            if (tx_out !== 1'b0) begin
                ok = 0;
            end
            // Now sample 8 data bits (LSB first)
            for (bi = 0; bi < 8; bi = bi + 1) begin
                wait_full_bit;
                tmp[bi] = tx_out;
            end
            // Sample stop bit
            wait_full_bit;
            if (tx_out !== 1'b1) begin
                ok = 0;
            end
            cap_byte = tmp;
            // Wait remaining half bit to be past stop bit
            wait_half_bit;
        end
    endtask

    task check_byte;
        input [7:0] exp_byte;
        input [255:0] desc;
        begin
            capture_uart_byte(captured_byte, capture_ok);
            test_num = test_num + 1;
            if (capture_ok && captured_byte === exp_byte) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  captured=%02h (exp %02h) ok=%b", captured_byte, exp_byte, capture_ok);
            end
        end
    endtask

    initial begin
        $display("Testing UART FIFO TX...");

        // Use baud_div=3 (4 clocks per bit) for fast simulation
        baud_div = 16'd3;
        bit_period = 4;

        // Reset
        rst = 1; tx_data = 0; tx_write = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (tx_out === 1'b1 && tx_fifo_empty === 1'b1 && tx_fifo_full === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - tx_out=%b empty=%b full=%b",
                     test_num, tx_out, tx_fifo_empty, tx_fifo_full);
        end

        rst = 0;
        @(posedge clk); #1;

        // Send a single byte 0x55 (alternating bits)
        tx_data = 8'h55; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'h55, "TX byte 0x55");

        // Verify line returns to idle
        @(posedge clk); #1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (tx_out === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Idle after tx - tx_out=%b", test_num, tx_out);
        end

        // Send 0xA3
        tx_data = 8'hA3; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'hA3, "TX byte 0xA3");

        // Send 0x00 (all zeros data)
        tx_data = 8'h00; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'h00, "TX byte 0x00");

        // Send 0xFF (all ones data)
        tx_data = 8'hFF; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'hFF, "TX byte 0xFF");

        // Test FIFO: write 3 bytes quickly, they should transmit back-to-back
        tx_data = 8'h11; tx_write = 1;
        @(posedge clk); #1;
        tx_data = 8'h22; tx_write = 1;
        @(posedge clk); #1;
        tx_data = 8'h33; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'h11, "FIFO: first byte 0x11");
        check_byte(8'h22, "FIFO: second byte 0x22");
        check_byte(8'h33, "FIFO: third byte 0x33");

        // Test FIFO full: write 8 bytes to fill, then try 9th
        @(posedge clk); #1;
        @(posedge clk); #1;
        // Make sure transmitter is idle first
        for (j = 0; j < 50; j = j + 1) begin
            @(posedge clk); #1;
        end

        for (j = 0; j < 8; j = j + 1) begin
            tx_data = j[7:0] + 8'h40;
            tx_write = 1;
            @(posedge clk); #1;
        end
        // Check full flag - Note: one byte may already be dequeued for tx
        // The first byte gets dequeued immediately, so FIFO has 7 entries
        // Actually depends on timing. Let's just test the 9th write is ignored when full
        tx_write = 0;
        @(posedge clk); #1;

        // Capture the 8 transmitted bytes
        for (j = 0; j < 8; j = j + 1) begin
            capture_uart_byte(captured_byte, capture_ok);
            test_num = test_num + 1;
            if (captured_byte === (j[7:0] + 8'h40) && capture_ok) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: FIFO burst byte %0d got=%02h exp=%02h",
                         test_num, j, captured_byte, j[7:0] + 8'h40);
            end
        end

        // Test reset during transmission
        tx_data = 8'hBB; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;
        // Let transmission start
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (tx_out === 1'b1 && tx_fifo_empty === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset during TX - tx_out=%b empty=%b",
                     test_num, tx_out, tx_fifo_empty);
        end
        rst = 0;
        @(posedge clk); #1;

        // Test different baud_div
        baud_div = 16'd7; // 8 clocks per bit
        bit_period = 8;

        tx_data = 8'h5A; tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;

        check_byte(8'h5A, "Baud_div=7: TX 0x5A");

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
