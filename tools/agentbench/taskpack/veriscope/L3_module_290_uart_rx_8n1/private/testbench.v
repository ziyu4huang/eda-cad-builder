`timescale 1ns/1ps

module tb_uart_rx_8n1;
    reg clk, rst, rx_in;
    wire [7:0] rx_data;
    wire rx_valid;

    uart_rx_8n1 uut(
        .clk(clk), .rst(rst),
        .rx_in(rx_in),
        .rx_data(rx_data), .rx_valid(rx_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Task to send a byte serially and verify reception
    task send_byte;
        input [7:0] data;
        integer i;
        begin
            // Start bit
            rx_in = 1'b0;
            @(posedge clk); #1;

            // 8 data bits, LSB first
            for (i = 0; i < 8; i = i + 1) begin
                rx_in = data[i];
                @(posedge clk); #1;
            end

            // Stop bit
            rx_in = 1'b1;
            @(posedge clk); #1;

            // Check rx_valid pulse and rx_data
            test_num = test_num + 1;
            if (rx_valid === 1'b1 && rx_data === data) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: sent=%h rx_data=%h rx_valid=%b (time=%0t)",
                         test_num, data, rx_data, rx_valid, $time);
            end

            // Verify rx_valid goes low next cycle
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (rx_valid === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: rx_valid should be 0 after pulse (time=%0t)",
                         test_num, $time);
            end
        end
    endtask

    initial begin
        $display("Testing UART RX 8N1...");
        rst = 1; rx_in = 1;  // Idle high
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Check initial idle: rx_valid should be 0
        test_num = test_num + 1;
        if (rx_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: rx_valid should be 0 at idle", test_num);
        end

        // Wait a few cycles in idle
        repeat(3) @(posedge clk);
        #1;

        // Test 1: Receive 0xA5 (10100101, LSB first: 1,0,1,0,0,1,0,1)
        send_byte(8'hA5);

        // Wait a gap between bytes
        repeat(3) @(posedge clk);
        #1;

        // Test 2: Receive 0x00
        send_byte(8'h00);

        repeat(2) @(posedge clk);
        #1;

        // Test 3: Receive 0xFF
        send_byte(8'hFF);

        repeat(2) @(posedge clk);
        #1;

        // Test 4: Receive 0x55
        send_byte(8'h55);

        repeat(2) @(posedge clk);
        #1;

        // Test 5: Receive 0xAA
        send_byte(8'hAA);

        // Test 6: Back-to-back bytes (no gap)
        send_byte(8'h42);

        // Test 7: Another back-to-back
        send_byte(8'hBD);

        repeat(2) @(posedge clk);
        #1;

        // Test 8: Receive 0x01 (single bit set)
        send_byte(8'h01);

        repeat(2) @(posedge clk);
        #1;

        // Test 9: Receive 0x80 (MSB only)
        send_byte(8'h80);

        repeat(2) @(posedge clk);
        #1;

        // Test 10: Verify data holds after reception
        // rx_data should still be 0x80 from previous
        test_num = test_num + 1;
        if (rx_data === 8'h80) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: rx_data should hold 0x80, got %h", test_num, rx_data);
        end

        // Test 11: Receive 0xC3
        send_byte(8'hC3);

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
