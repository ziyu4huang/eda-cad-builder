`timescale 1ns/1ps

module tb_uart_tx_8n1;
    reg clk, rst, tx_start;
    reg [7:0] tx_data;
    wire tx_out, tx_busy;

    uart_tx_8n1 uut(
        .clk(clk), .rst(rst),
        .tx_start(tx_start), .tx_data(tx_data),
        .tx_out(tx_out), .tx_busy(tx_busy)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_signal;
        input expected_tx;
        input expected_busy;
        input [79:0] label;
        begin
            test_num = test_num + 1;
            if (tx_out === expected_tx && tx_busy === expected_busy) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d (%0s): tx_out=%b (exp %b) tx_busy=%b (exp %b) time=%0t",
                         test_num, label, tx_out, expected_tx, tx_busy, expected_busy, $time);
            end
        end
    endtask

    // Task to transmit a byte and verify the complete bit stream
    task transmit_and_verify;
        input [7:0] data;
        integer i;
        begin
            // Initiate transmission
            tx_data = data;
            tx_start = 1;
            @(posedge clk); #1;
            tx_start = 0;

            // Check start bit (tx_out should be 0, busy should be 1)
            check_signal(1'b0, 1'b1, "start_bit");

            // Check 8 data bits (LSB first)
            for (i = 0; i < 8; i = i + 1) begin
                @(posedge clk); #1;
                check_signal(data[i], 1'b1, "data_bit ");
            end

            // Check stop bit
            @(posedge clk); #1;
            check_signal(1'b1, 1'b1, "stop_bit ");

            // After stop bit, should go idle
            @(posedge clk); #1;
            check_signal(1'b1, 1'b0, "idle     ");
        end
    endtask

    initial begin
        $display("Testing UART TX 8N1...");
        rst = 1; tx_start = 0; tx_data = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Check idle state
        check_signal(1'b1, 1'b0, "idle_init");

        // Transmit 0xA5 = 10100101
        // LSB first: 1,0,1,0,0,1,0,1
        transmit_and_verify(8'hA5);

        // Transmit 0x00 - all zeros
        transmit_and_verify(8'h00);

        // Transmit 0xFF - all ones
        transmit_and_verify(8'hFF);

        // Transmit 0x55 = 01010101
        transmit_and_verify(8'h55);

        // Test: tx_start ignored while busy
        // Start transmitting 0xCC
        tx_data = 8'hCC;
        tx_start = 1;
        @(posedge clk); #1;
        tx_start = 0;
        // Now in start bit. Try to start 0xDD during data bit 0
        @(posedge clk); #1;
        tx_start = 1;
        tx_data = 8'hDD;  // This should be ignored
        @(posedge clk); #1;
        tx_start = 0;
        tx_data = 8'h00;
        // Let the 0xCC finish: we consumed start + 2 data, need 6 data + stop + idle
        repeat(8) @(posedge clk);
        #1;
        // Now check we are idle (meaning 0xDD was ignored)
        check_signal(1'b1, 1'b0, "ign_busy ");

        // Transmit 0x42
        transmit_and_verify(8'h42);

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
