`timescale 1ns/1ps

module tb_spi2par_bridge;

    reg clk, rst;
    reg sclk_reg, mosi_reg, ss_n_reg;
    wire [7:0] data_out;
    wire [7:0] addr_out;
    wire write_en;
    reg [7:0] data_in;
    wire read_data_ready;

    spi2par_bridge uut (
        .clk(clk), .rst(rst),
        .sclk(sclk_reg), .mosi(mosi_reg), .ss_n(ss_n_reg),
        .data_out(data_out), .addr_out(addr_out),
        .write_en(write_en), .data_in(data_in),
        .read_data_ready(read_data_ready)
    );

    // System clock: 10ns period
    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    // SPI clock half-period: 40ns (slow enough for synchronizers to track)
    // System clk is 10ns, so SPI bit period is 80ns = 8 system clocks
    // This gives synchronizers plenty of time.

    task spi_send_frame;
        input [23:0] frame;
        integer bit_idx;
        begin
            ss_n_reg = 0;
            // Wait for SS synchronization (a few system clocks)
            #100;
            sclk_reg = 0;
            for (bit_idx = 23; bit_idx >= 0; bit_idx = bit_idx - 1) begin
                mosi_reg = frame[bit_idx];
                #40;
                sclk_reg = 1;  // Rising edge - data sampled
                #40;
                sclk_reg = 0;
            end
            #40;
            ss_n_reg = 1;
            #100;
        end
    endtask

    // Wait for write_en or read_data_ready pulse, with timeout
    task wait_for_write;
        input [255:0] desc;
        integer timeout_cnt;
        begin
            timeout_cnt = 0;
            while (write_en !== 1'b1 && timeout_cnt < 200) begin
                @(posedge clk);
                #1;
                timeout_cnt = timeout_cnt + 1;
            end
            if (timeout_cnt >= 200) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - write_en never asserted", test_num, desc);
            end
        end
    endtask

    task wait_for_read;
        input [255:0] desc;
        integer timeout_cnt;
        begin
            timeout_cnt = 0;
            while (read_data_ready !== 1'b1 && timeout_cnt < 200) begin
                @(posedge clk);
                #1;
                timeout_cnt = timeout_cnt + 1;
            end
            if (timeout_cnt >= 200) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - read_data_ready never asserted", test_num, desc);
            end
        end
    endtask

    task check_write;
        input [7:0] exp_addr;
        input [7:0] exp_data;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (addr_out !== exp_addr || data_out !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - addr=%h (exp %h), data=%h (exp %h)",
                         test_num, desc, addr_out, exp_addr, data_out, exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_read_addr;
        input [7:0] exp_addr;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (addr_out !== exp_addr) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - addr=%h (exp %h)",
                         test_num, desc, addr_out, exp_addr);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    reg write_en_seen;
    reg read_ready_seen;

    initial begin
        $display("Testing SPI-to-Parallel Bridge...");

        rst = 1; sclk_reg = 0; mosi_reg = 0; ss_n_reg = 1; data_in = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (write_en !== 1'b0 && read_data_ready !== 1'b0) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - outputs not zero", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 2: Write operation - addr=0x42, data=0xAB
        // Frame: 0 (write) + 0000000 (reserved) + 01000010 (0x42) + 10101011 (0xAB)
        // = 24'b0_0000000_01000010_10101011 = 24'h0042AB
        fork
            spi_send_frame(24'h0042AB);
            begin
                wait_for_write("Write addr=0x42 data=0xAB");
                check_write(8'h42, 8'hAB, "Write addr=0x42 data=0xAB");
            end
        join

        // Test 3: Write operation - addr=0xFF, data=0x00
        // Frame: 0_0000000_11111111_00000000 = 24'h00FF00
        fork
            spi_send_frame(24'h00FF00);
            begin
                wait_for_write("Write addr=0xFF data=0x00");
                check_write(8'hFF, 8'h00, "Write addr=0xFF data=0x00");
            end
        join

        // Test 4: Write operation - addr=0x00, data=0xFF
        // Frame: 24'h0000FF
        fork
            spi_send_frame(24'h0000FF);
            begin
                wait_for_write("Write addr=0x00 data=0xFF");
                check_write(8'h00, 8'hFF, "Write addr=0x00 data=0xFF");
            end
        join

        // Test 5: Read operation - addr=0x42
        // Frame: 1_0000000_01000010_00000000 = 24'h804200
        data_in = 8'hDE;
        fork
            spi_send_frame(24'h804200);
            begin
                wait_for_read("Read addr=0x42");
                check_read_addr(8'h42, "Read addr=0x42");
            end
        join

        // Test 6: Read operation - addr=0xBE
        // Frame: 1_0000000_10111110_00000000 = 24'h80BE00
        data_in = 8'h55;
        fork
            spi_send_frame(24'h80BE00);
            begin
                wait_for_read("Read addr=0xBE");
                check_read_addr(8'hBE, "Read addr=0xBE");
            end
        join

        // Test 7: Write with all ones addr - addr=0xFF, data=0xFF
        // Frame: 24'h00FFFF
        fork
            spi_send_frame(24'h00FFFF);
            begin
                wait_for_write("Write addr=0xFF data=0xFF");
                check_write(8'hFF, 8'hFF, "Write addr=0xFF data=0xFF");
            end
        join

        // Test 8: Write addr=0xA5, data=0x5A
        fork
            spi_send_frame(24'h00A55A);
            begin
                wait_for_write("Write addr=0xA5 data=0x5A");
                check_write(8'hA5, 8'h5A, "Write addr=0xA5 data=0x5A");
            end
        join

        // Test 9: Read operation - addr=0x00
        fork
            spi_send_frame(24'h800000);
            begin
                wait_for_read("Read addr=0x00");
                check_read_addr(8'h00, "Read addr=0x00");
            end
        join

        // Test 10: Write after reset
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        fork
            spi_send_frame(24'h001234);
            begin
                wait_for_write("Write after reset addr=0x12 data=0x34");
                check_write(8'h12, 8'h34, "Write after reset addr=0x12 data=0x34");
            end
        join

        // Test 11: Verify write_en is just a pulse (1 cycle)
        // We check that write_en goes low after a few clocks
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (write_en !== 1'b0) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: write_en not cleared after pulse", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 12: Write addr=0x55, data=0xAA
        fork
            spi_send_frame(24'h0055AA);
            begin
                wait_for_write("Write addr=0x55 data=0xAA");
                check_write(8'h55, 8'hAA, "Write addr=0x55 data=0xAA");
            end
        join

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
