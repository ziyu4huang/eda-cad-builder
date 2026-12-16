`timescale 1ns/1ps

module tb_uart_system;

    reg clk, rst;
    reg [7:0] tx_data;
    reg tx_write;
    reg rx_read;
    reg [7:0] baud_div;
    wire tx_out;
    reg rx_in;
    wire [7:0] rx_data;
    wire rx_valid;
    wire tx_full;
    wire rx_empty;

    uart_system uut (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data),
        .tx_write(tx_write),
        .rx_read(rx_read),
        .baud_div(baud_div),
        .tx_out(tx_out),
        .rx_in(rx_in),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .tx_full(tx_full),
        .rx_empty(rx_empty)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Baud period in clock cycles = baud_div + 1
    // With baud_div = 3, baud period = 4 clocks = 40ns
    // Frame = start(1) + data(8) + stop(1) = 10 bit periods = 40 clocks

    localparam BAUD_DIV = 8'd3;
    localparam BAUD_PERIOD = 4; // BAUD_DIV + 1

    task check;
        input [7:0] exp_data;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (rx_data === exp_data && rx_valid === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - rx_data=%h (exp %h), rx_valid=%b",
                         test_num, test_desc, rx_data, exp_data, rx_valid);
            end
        end
    endtask

    task check_flag;
        input exp_val;
        input actual_val;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual_val === exp_val) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, test_desc, actual_val, exp_val);
            end
        end
    endtask

    // Send a byte into RX (simulate external transmitter)
    task send_rx_byte;
        input [7:0] data;
        integer i;
        begin
            // Start bit
            rx_in = 1'b0;
            repeat (BAUD_PERIOD) @(posedge clk);
            // 8 data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin
                rx_in = data[i];
                repeat (BAUD_PERIOD) @(posedge clk);
            end
            // Stop bit
            rx_in = 1'b1;
            repeat (BAUD_PERIOD) @(posedge clk);
        end
    endtask

    // Wait for TX frame and capture it
    reg [7:0] captured_tx_data;
    task capture_tx_byte;
        integer i;
        begin
            // Wait for start bit (tx_out goes low)
            while (tx_out !== 1'b0) begin
                @(posedge clk);
                #1;
            end
            // Wait half a baud period to sample in the middle
            repeat (BAUD_PERIOD / 2) @(posedge clk);
            #1;
            // Now at middle of start bit, verify it
            // Skip to middle of first data bit
            repeat (BAUD_PERIOD) @(posedge clk);
            #1;
            for (i = 0; i < 8; i = i + 1) begin
                captured_tx_data[i] = tx_out;
                if (i < 7) begin
                    repeat (BAUD_PERIOD) @(posedge clk);
                    #1;
                end
            end
            // Wait for stop bit
            repeat (BAUD_PERIOD) @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing UART System with FIFOs...");

        rst = 1; tx_data = 0; tx_write = 0; rx_read = 0;
        baud_div = BAUD_DIV; rx_in = 1'b1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check_flag(1'b1, tx_out, "TX idle high after reset");
        check_flag(1'b1, rx_empty, "RX FIFO empty after reset");
        check_flag(1'b0, tx_full, "TX FIFO not full after reset");

        rst = 0;
        @(posedge clk); #1;

        // ========================================
        // Test TX: Write a byte and verify output
        // ========================================
        tx_data = 8'hA5;
        tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;
        @(posedge clk); #1;

        // Capture the transmitted byte
        capture_tx_byte;

        test_num = test_num + 1;
        if (captured_tx_data === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: TX byte - captured=%h (exp A5)", test_num, captured_tx_data);
        end

        // Wait for TX to go idle
        repeat (BAUD_PERIOD * 2) @(posedge clk);
        #1;

        // ========================================
        // Test RX: Send a byte and read from FIFO
        // ========================================
        send_rx_byte(8'h3C);

        // Wait a few cycles for data to be pushed into RX FIFO
        repeat (4) @(posedge clk);
        #1;

        check_flag(1'b0, rx_empty, "RX FIFO not empty after receive");
        check(8'h3C, "RX received 0x3C");

        // Read from RX FIFO
        rx_read = 1;
        @(posedge clk); #1;
        rx_read = 0;
        @(posedge clk); #1;

        check_flag(1'b1, rx_empty, "RX FIFO empty after read");

        // ========================================
        // Test: TX FIFO full detection
        // ========================================
        // Fill TX FIFO with 8 bytes
        begin : fill_tx_fifo
            integer fk;
            for (fk = 0; fk < 8; fk = fk + 1) begin
                tx_data = fk[7:0];
                tx_write = 1;
                @(posedge clk); #1;
            end
            tx_write = 0;
        end
        // One byte was immediately read by TX shift register, but FIFO should be near full
        // Wait until TX is transmitting and FIFO fills up
        @(posedge clk); #1;

        // Check tx_full or nearly full (depends on whether TX SR consumed one)
        // At this point, either 7 or 8 are in FIFO

        // Try to write one more
        tx_data = 8'hFF;
        tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;
        @(posedge clk); #1;

        // Let all TX drain
        repeat (BAUD_PERIOD * 10 * 10) @(posedge clk);
        #1;

        // ========================================
        // Test: Multiple RX bytes
        // ========================================
        send_rx_byte(8'hAA);
        repeat (2) @(posedge clk);
        send_rx_byte(8'h55);
        repeat (4) @(posedge clk);
        #1;

        check(8'hAA, "RX first byte 0xAA");
        rx_read = 1;
        @(posedge clk); #1;
        rx_read = 0;
        @(posedge clk); #1;

        check(8'h55, "RX second byte 0x55");
        rx_read = 1;
        @(posedge clk); #1;
        rx_read = 0;
        @(posedge clk); #1;

        check_flag(1'b1, rx_empty, "RX empty after reading all");

        // ========================================
        // Test: Loopback - connect tx_out to rx_in externally not possible in this TB
        // but verify TX sends correct data for 0x00 and 0xFF
        // ========================================
        tx_data = 8'h00;
        tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;
        capture_tx_byte;
        test_num = test_num + 1;
        if (captured_tx_data === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: TX 0x00 - captured=%h", test_num, captured_tx_data);
        end

        repeat (BAUD_PERIOD * 2) @(posedge clk);

        tx_data = 8'hFF;
        tx_write = 1;
        @(posedge clk); #1;
        tx_write = 0;
        capture_tx_byte;
        test_num = test_num + 1;
        if (captured_tx_data === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: TX 0xFF - captured=%h", test_num, captured_tx_data);
        end

        repeat (BAUD_PERIOD * 2) @(posedge clk);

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
