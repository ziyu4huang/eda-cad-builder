`timescale 1ns/1ps

module tb_spi_slave;

    reg clk;
    reg rst;
    reg sclk;
    reg mosi;
    reg ss_n;
    wire miso;
    wire [7:0] rx_data;
    wire rx_valid;
    reg [7:0] tx_data;
    reg tx_load;

    spi_slave uut (
        .clk(clk),
        .rst(rst),
        .sclk(sclk),
        .mosi(mosi),
        .ss_n(ss_n),
        .miso(miso),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .tx_data(tx_data),
        .tx_load(tx_load)
    );

    // System clock: 10ns period (100 MHz)
    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // SPI clock period: ~80ns (much slower than system clock)
    // Each half-period = 40ns = 8 system clock cycles
    localparam SCLK_HALF = 40;

    // Wait for synchronizers to settle (3 clk cycles for double-flop + edge detect)
    task wait_sync;
        begin
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
            @(posedge clk); #1;
        end
    endtask

    // Send 8 bits over SPI (MSB first) and capture MISO
    // Returns received byte in miso_byte
    task spi_transfer;
        input [7:0] send_byte;
        output [7:0] miso_byte;
        integer i;
        reg [7:0] captured;
        begin
            captured = 8'd0;
            for (i = 7; i >= 0; i = i - 1) begin
                // Set MOSI before rising edge
                mosi = send_byte[i];
                #(SCLK_HALF);
                // Rising edge of SCLK - slave samples MOSI
                sclk = 1;
                // Capture MISO just before or at rising edge (already driven)
                captured = {captured[6:0], miso};
                #(SCLK_HALF);
                // Falling edge of SCLK - slave shifts out next bit
                sclk = 0;
            end
            miso_byte = captured;
        end
    endtask

    reg [7:0] miso_captured;

    initial begin
        $display("Testing SPI Slave Interface...");

        // Initialize
        rst = 1;
        sclk = 0;
        mosi = 0;
        ss_n = 1;
        tx_data = 8'd0;
        tx_load = 0;

        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        test_num = test_num + 1;
        if (miso === 1'b0 && rx_valid === 1'b0 && rx_data === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - miso=%b rx_valid=%b rx_data=%h",
                     test_num, miso, rx_valid, rx_data);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 1: Load TX data, then do a transfer
        tx_data = 8'hA5;
        tx_load = 1;
        @(posedge clk); #1;
        tx_load = 0;

        // Wait a bit, then assert SS
        @(posedge clk); #1;
        @(posedge clk); #1;

        ss_n = 0;
        // Wait for synchronizers to detect SS falling
        wait_sync;
        wait_sync;

        // Do SPI transfer: send 0x3C, expect to receive 0xA5 on MISO
        spi_transfer(8'h3C, miso_captured);

        // Wait for rx_valid to propagate through synchronizers
        wait_sync;
        wait_sync;
        wait_sync;

        // Check rx_data
        test_num = test_num + 1;
        if (rx_data === 8'h3C) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RX data - got 0x%h (exp 0x3C)", test_num, rx_data);
        end

        // Deassert SS
        ss_n = 1;
        wait_sync;
        wait_sync;

        // Test 2: Another transfer with different data
        tx_data = 8'hFF;
        tx_load = 1;
        @(posedge clk); #1;
        tx_load = 0;
        @(posedge clk); #1;

        ss_n = 0;
        wait_sync;
        wait_sync;

        spi_transfer(8'h55, miso_captured);

        wait_sync;
        wait_sync;
        wait_sync;

        test_num = test_num + 1;
        if (rx_data === 8'h55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RX data - got 0x%h (exp 0x55)", test_num, rx_data);
        end

        ss_n = 1;
        wait_sync;
        wait_sync;

        // Test 3: Transfer 0x00
        tx_data = 8'h00;
        tx_load = 1;
        @(posedge clk); #1;
        tx_load = 0;
        @(posedge clk); #1;

        ss_n = 0;
        wait_sync;
        wait_sync;

        spi_transfer(8'hAA, miso_captured);
        wait_sync;
        wait_sync;
        wait_sync;

        test_num = test_num + 1;
        if (rx_data === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RX data - got 0x%h (exp 0xAA)", test_num, rx_data);
        end

        ss_n = 1;
        wait_sync;
        wait_sync;

        // Test 4: Transfer 0xFF receive
        tx_data = 8'h12;
        tx_load = 1;
        @(posedge clk); #1;
        tx_load = 0;
        @(posedge clk); #1;

        ss_n = 0;
        wait_sync;
        wait_sync;

        spi_transfer(8'hFF, miso_captured);
        wait_sync;
        wait_sync;
        wait_sync;

        test_num = test_num + 1;
        if (rx_data === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: RX data - got 0x%h (exp 0xFF)", test_num, rx_data);
        end

        ss_n = 1;
        wait_sync;
        wait_sync;

        // Test 5: MISO should be 0 when SS is inactive
        test_num = test_num + 1;
        if (miso === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: MISO should be 0 when SS inactive - got %b", test_num, miso);
        end

        // Test 6: Transfer with walking 1 pattern
        tx_data = 8'h80;
        tx_load = 1;
        @(posedge clk); #1;
        tx_load = 0;
        @(posedge clk); #1;

        ss_n = 0;
        wait_sync;
        wait_sync;

        spi_transfer(8'h01, miso_captured);
        wait_sync;
        wait_sync;
        wait_sync;

        test_num = test_num + 1;
        if (rx_data === 8'h01) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Walking 1 - got 0x%h (exp 0x01)", test_num, rx_data);
        end

        ss_n = 1;
        wait_sync;
        wait_sync;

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
