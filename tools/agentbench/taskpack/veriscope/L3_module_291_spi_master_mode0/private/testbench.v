`timescale 1ns/1ps

module tb_spi_master_mode0;
    reg clk, rst, start;
    reg [7:0] mosi_data;
    reg miso;
    wire sclk, mosi, cs_n, done;
    wire [7:0] rx_data;

    spi_master_mode0 uut(
        .clk(clk), .rst(rst),
        .start(start), .mosi_data(mosi_data),
        .miso(miso),
        .sclk(sclk), .mosi(mosi), .cs_n(cs_n),
        .rx_data(rx_data), .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Capture MOSI bits during a transfer
    reg [7:0] captured_mosi;
    reg [7:0] miso_pattern;
    integer mosi_idx;

    task spi_transfer;
        input [7:0] tx_byte;
        input [7:0] miso_byte;
        integer i;
        begin
            mosi_data = tx_byte;
            miso_pattern = miso_byte;
            start = 1;
            miso = miso_byte[7];  // MSB first for MISO too
            @(posedge clk); #1;
            start = 0;

            // cs_n should now be low
            test_num = test_num + 1;
            if (cs_n === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: cs_n should be 0 after start", test_num);
            end

            captured_mosi = 8'd0;

            // 8 bit clocks (each is 2 system clocks: rising + falling)
            for (i = 0; i < 8; i = i + 1) begin
                // Present MISO bit for this cycle (MSB first)
                miso = miso_byte[7-i];

                // Wait for rising edge of sclk (LEADING state)
                @(posedge clk); #1;

                // Capture MOSI on rising sclk edge
                captured_mosi = {captured_mosi[6:0], mosi};

                // Wait for falling edge of sclk (TRAILING state)
                @(posedge clk); #1;
            end

            // Check captured MOSI matches tx_byte
            test_num = test_num + 1;
            if (captured_mosi === tx_byte) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: MOSI captured=%h expected=%h", test_num, captured_mosi, tx_byte);
            end

            // Wait for FINISH state
            @(posedge clk); #1;

            // Check done pulse and rx_data
            test_num = test_num + 1;
            if (done === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: done should be 1", test_num);
            end

            test_num = test_num + 1;
            if (rx_data === miso_byte) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: rx_data=%h expected=%h", test_num, rx_data, miso_byte);
            end

            test_num = test_num + 1;
            if (cs_n === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: cs_n should be 1 after done", test_num);
            end

            // Wait for done to deassert
            @(posedge clk); #1;
            test_num = test_num + 1;
            if (done === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: done should return to 0", test_num);
            end
        end
    endtask

    initial begin
        $display("Testing SPI Master Mode 0...");
        rst = 1; start = 0; mosi_data = 0; miso = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Check idle state
        test_num = test_num + 1;
        if (cs_n === 1'b1 && sclk === 1'b0 && done === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: idle state incorrect", test_num);
        end

        // Transfer 1: Send 0xA5, receive 0x5A
        spi_transfer(8'hA5, 8'h5A);

        // Transfer 2: Send 0xFF, receive 0x00
        spi_transfer(8'hFF, 8'h00);

        // Transfer 3: Send 0x00, receive 0xFF
        spi_transfer(8'h00, 8'hFF);

        // Transfer 4: Send 0x55, receive 0xAA
        spi_transfer(8'h55, 8'hAA);

        // Transfer 5: Send 0xC3, receive 0x3C
        spi_transfer(8'hC3, 8'h3C);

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
