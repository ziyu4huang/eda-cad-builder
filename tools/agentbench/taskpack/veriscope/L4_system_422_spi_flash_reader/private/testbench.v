`timescale 1ns/1ps

module tb_spi_flash_reader;

    reg clk, rst;
    reg start;
    reg [23:0] flash_addr;
    reg [3:0] num_bytes;
    wire [7:0] data_out;
    wire data_valid;
    wire busy;
    wire sclk;
    wire mosi;
    reg miso;
    wire cs_n;

    spi_flash_reader uut (
        .clk(clk), .rst(rst),
        .start(start), .flash_addr(flash_addr), .num_bytes(num_bytes),
        .data_out(data_out), .data_valid(data_valid), .busy(busy),
        .sclk(sclk), .mosi(mosi), .miso(miso), .cs_n(cs_n)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input cond;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (cond) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
            end
        end
    endtask

    // Flash model state
    reg [7:0] flash_data [0:15];
    integer spi_bit_count;
    integer flash_byte_idx;
    integer flash_bit_idx;
    reg in_data_phase;
    reg sclk_prev;

    initial begin
        spi_bit_count = 0;
        miso = 0;
        in_data_phase = 0;
        flash_byte_idx = 0;
        flash_bit_idx = 7;
        sclk_prev = 0;
        // Preload flash data
        flash_data[0]  = 8'hDE;
        flash_data[1]  = 8'hAD;
        flash_data[2]  = 8'hBE;
        flash_data[3]  = 8'hEF;
        flash_data[4]  = 8'h12;
        flash_data[5]  = 8'h34;
        flash_data[6]  = 8'h56;
        flash_data[7]  = 8'h78;
        flash_data[8]  = 8'h9A;
        flash_data[9]  = 8'hBC;
        flash_data[10] = 8'hDE;
        flash_data[11] = 8'hF0;
        flash_data[12] = 8'hAA;
        flash_data[13] = 8'hBB;
        flash_data[14] = 8'hCC;
        flash_data[15] = 8'hDD;
    end

    // Flash model: clk-synchronous, detects sclk edges
    always @(posedge clk) begin
        #1;
        if (cs_n == 1'b1) begin
            // Reset flash model when CS is deasserted
            spi_bit_count = 0;
            in_data_phase = 0;
            flash_byte_idx = 0;
            flash_bit_idx = 7;
            miso = 0;
        end else begin
            // Detect sclk rising edge
            if (sclk == 1'b1 && sclk_prev == 1'b0) begin
                if (!in_data_phase) begin
                    spi_bit_count = spi_bit_count + 1;
                    if (spi_bit_count >= 32) begin
                        in_data_phase = 1;
                        flash_byte_idx = 0;
                        flash_bit_idx = 7;
                    end
                end else begin
                    // Advance to next bit after rising edge samples current
                    flash_bit_idx = flash_bit_idx - 1;
                    if (flash_bit_idx < 0) begin
                        flash_bit_idx = 7;
                        flash_byte_idx = flash_byte_idx + 1;
                    end
                end
            end
            // Detect sclk falling edge: drive MISO for data phase
            if (sclk == 1'b0 && sclk_prev == 1'b1) begin
                if (in_data_phase) begin
                    miso = flash_data[flash_byte_idx][flash_bit_idx];
                end
            end
        end
        sclk_prev = sclk;
    end

    // Collect received data
    reg [7:0] received_bytes [0:15];
    integer rcv_count;
    initial rcv_count = 0;

    always @(posedge clk) begin
        #1;
        if (data_valid) begin
            received_bytes[rcv_count] = data_out;
            rcv_count = rcv_count + 1;
        end
    end

    integer i;
    integer wait_cnt;

    initial begin
        $display("Testing SPI Flash Reader...");

        rst = 1; start = 0; flash_addr = 0; num_bytes = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(cs_n === 1'b1, "Reset: cs_n=1");
        check(sclk === 1'b0, "Reset: sclk=0");
        check(busy === 1'b0, "Reset: busy=0");
        check(data_valid === 1'b0, "Reset: data_valid=0");

        rst = 0;
        @(posedge clk); #1;

        // ---- Test: Read 1 byte from address 0x000000 ----
        rcv_count = 0;
        flash_addr = 24'h000000; num_bytes = 4'd1; start = 1;
        @(posedge clk); #1;
        start = 0;

        check(busy === 1'b1, "Read 1 byte: busy=1");
        check(cs_n === 1'b0, "Read 1 byte: cs_n=0");

        // Wait for transaction to complete
        wait_cnt = 0;
        while (busy === 1'b1 && wait_cnt < 500) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(busy === 1'b0, "Read 1 byte: busy cleared");
        check(cs_n === 1'b1, "Read 1 byte: cs_n=1 after done");
        check(rcv_count == 1, "Read 1 byte: got 1 data_valid pulse");
        check(received_bytes[0] === 8'hDE, "Read 1 byte: data = 0xDE");

        @(posedge clk); #1;
        @(posedge clk); #1;

        // ---- Test: Read 4 bytes from address 0x000000 ----
        rcv_count = 0;
        flash_addr = 24'h000000; num_bytes = 4'd4; start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (busy === 1'b1 && wait_cnt < 500) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(rcv_count == 4, "Read 4 bytes: got 4 data_valid pulses");
        check(received_bytes[0] === 8'hDE, "Read 4 bytes: byte0=0xDE");
        check(received_bytes[1] === 8'hAD, "Read 4 bytes: byte1=0xAD");
        check(received_bytes[2] === 8'hBE, "Read 4 bytes: byte2=0xBE");
        check(received_bytes[3] === 8'hEF, "Read 4 bytes: byte3=0xEF");

        @(posedge clk); #1;
        @(posedge clk); #1;

        // ---- Test: Read 0 bytes (command+address only) ----
        rcv_count = 0;
        flash_addr = 24'hABCDEF; num_bytes = 4'd0; start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (busy === 1'b1 && wait_cnt < 500) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(rcv_count == 0, "Read 0 bytes: no data_valid");
        check(cs_n === 1'b1, "Read 0 bytes: cs_n=1 after done");

        @(posedge clk); #1;
        @(posedge clk); #1;

        // ---- Test: SCLK idles low ----
        check(sclk === 1'b0, "Idle: sclk=0");

        // ---- Test: Start ignored when busy ----
        rcv_count = 0;
        flash_addr = 24'h000000; num_bytes = 4'd2; start = 1;
        @(posedge clk); #1;
        // Try to start another while busy
        flash_addr = 24'hFFFFFF; num_bytes = 4'd8;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (busy === 1'b1 && wait_cnt < 500) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        // Should have completed original transaction (2 bytes)
        check(rcv_count == 2, "Start when busy: only original 2 bytes");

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

    // Timeout
    initial begin
        #200000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
