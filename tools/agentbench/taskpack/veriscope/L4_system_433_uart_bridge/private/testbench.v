`timescale 1ns/1ps

module tb_uart_mem_bridge;

    reg clk, rst;
    reg rx_in;
    wire tx_out;
    wire [7:0] mem_addr;
    reg [7:0] mem_rdata;
    wire [7:0] mem_wdata;
    wire mem_we, mem_re;

    localparam CLKS_PER_BIT = 8;
    localparam BIT_PERIOD = CLKS_PER_BIT * 10; // 10ns per clk * 8 = 80ns per bit

    uart_mem_bridge #(.CLKS_PER_BIT(CLKS_PER_BIT)) uut (
        .clk(clk), .rst(rst),
        .rx_in(rx_in), .tx_out(tx_out),
        .mem_addr(mem_addr), .mem_rdata(mem_rdata),
        .mem_wdata(mem_wdata), .mem_we(mem_we), .mem_re(mem_re)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Simple memory model
    reg [7:0] memory [0:255];
    integer mi;

    // Combinational memory read
    always @(*) begin
        mem_rdata = memory[mem_addr];
    end

    // Memory write
    always @(posedge clk) begin
        if (mem_we) begin
            memory[mem_addr] <= mem_wdata;
        end
    end

    // Task to send a byte over UART (LSB first)
    task uart_send_byte;
        input [7:0] data;
        integer bi;
        begin
            // Start bit
            rx_in = 1'b0;
            #BIT_PERIOD;
            // Data bits (LSB first)
            for (bi = 0; bi < 8; bi = bi + 1) begin
                rx_in = data[bi];
                #BIT_PERIOD;
            end
            // Stop bit
            rx_in = 1'b1;
            #BIT_PERIOD;
            // Inter-byte gap
            #BIT_PERIOD;
        end
    endtask

    // Task to receive a byte from UART TX (LSB first)
    reg [7:0] rx_received;
    task uart_receive_byte;
        integer bi;
        integer timeout;
        begin
            // Wait for start bit (tx_out goes low)
            timeout = 0;
            while (tx_out !== 1'b0 && timeout < 50000) begin
                #1;
                timeout = timeout + 1;
            end
            if (timeout >= 50000) begin
                test_num = test_num + 1;
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: TX start bit timeout", test_num);
                rx_received = 8'hXX;
            end else begin
                // Wait to middle of start bit
                #(BIT_PERIOD / 2);
                // Sample data bits
                #BIT_PERIOD; // Skip to middle of bit 0
                for (bi = 0; bi < 8; bi = bi + 1) begin
                    rx_received[bi] = tx_out;
                    if (bi < 7) #BIT_PERIOD;
                end
                // Wait for stop bit
                #BIT_PERIOD;
                #(BIT_PERIOD / 2);
            end
        end
    endtask

    task check_byte;
        input [7:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (rx_received !== expected) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %h (exp %h)",
                         test_num, desc, rx_received, expected);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_mem;
        input [7:0] addr;
        input [7:0] exp_data;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (memory[addr] !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - mem[%h]=%h (exp %h)",
                         test_num, desc, addr, memory[addr], exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing UART-to-Memory Bridge...");

        rst = 1; rx_in = 1;
        for (mi = 0; mi < 256; mi = mi + 1) begin
            memory[mi] = mi[7:0];
        end
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: Check idle state
        test_num = test_num + 1;
        if (tx_out !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: tx_out not idle high", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Test 2: Read command - R 0x10 -> should return memory[0x10] = 0x10
        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'h10); // addr = 0x10
            end
            begin
                // Wait for response after commands are sent
                #(BIT_PERIOD * 22); // Wait for both bytes to be received (~20 bit periods)
                uart_receive_byte;
                check_byte(8'h10, "Read addr=0x10");
            end
        join

        #(BIT_PERIOD * 2);

        // Test 3: Write command - W 0x20 0xAB -> memory[0x20] = 0xAB, response = 'O'
        fork
            begin
                uart_send_byte(8'h57); // 'W'
                uart_send_byte(8'h20); // addr = 0x20
                uart_send_byte(8'hAB); // data = 0xAB
            end
            begin
                #(BIT_PERIOD * 32); // Wait for all 3 bytes
                uart_receive_byte;
                check_byte(8'h4F, "Write ack: 'O'");
            end
        join

        #(BIT_PERIOD * 2);
        check_mem(8'h20, 8'hAB, "Write: mem[0x20]=0xAB");

        // Test 4: Read back what was written
        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'h20); // addr = 0x20
            end
            begin
                #(BIT_PERIOD * 22);
                uart_receive_byte;
                check_byte(8'hAB, "Read back addr=0x20=0xAB");
            end
        join

        #(BIT_PERIOD * 2);

        // Test 5: Write to addr 0x00
        fork
            begin
                uart_send_byte(8'h57); // 'W'
                uart_send_byte(8'h00); // addr = 0x00
                uart_send_byte(8'hFF); // data = 0xFF
            end
            begin
                #(BIT_PERIOD * 32);
                uart_receive_byte;
                check_byte(8'h4F, "Write ack addr=0x00");
            end
        join

        #(BIT_PERIOD * 2);
        check_mem(8'h00, 8'hFF, "Write: mem[0x00]=0xFF");

        // Test 6: Read addr 0xFF
        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'hFF); // addr = 0xFF
            end
            begin
                #(BIT_PERIOD * 22);
                uart_receive_byte;
                check_byte(8'hFF, "Read addr=0xFF");
            end
        join

        #(BIT_PERIOD * 2);

        // Test 7: Write then read sequence
        fork
            begin
                uart_send_byte(8'h57); // 'W'
                uart_send_byte(8'h42); // addr = 0x42
                uart_send_byte(8'h5A); // data = 0x5A
            end
            begin
                #(BIT_PERIOD * 32);
                uart_receive_byte;
                check_byte(8'h4F, "Write ack addr=0x42");
            end
        join

        #(BIT_PERIOD * 2);

        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'h42); // addr = 0x42
            end
            begin
                #(BIT_PERIOD * 22);
                uart_receive_byte;
                check_byte(8'h5A, "Read back addr=0x42=0x5A");
            end
        join

        #(BIT_PERIOD * 2);

        // Test 8: Invalid command - should be ignored
        uart_send_byte(8'h41); // 'A' - invalid
        #(BIT_PERIOD * 5);
        // Now send a valid read to verify bridge still works
        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'h42); // addr = 0x42
            end
            begin
                #(BIT_PERIOD * 22);
                uart_receive_byte;
                check_byte(8'h5A, "Read after invalid cmd");
            end
        join

        #(BIT_PERIOD * 2);

        // Test 9: Reset and verify
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        #(BIT_PERIOD * 2);

        test_num = test_num + 1;
        if (tx_out !== 1'b1) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: tx_out not idle after reset", test_num);
        end else begin
            pass_count = pass_count + 1;
        end

        // Verify bridge works after reset
        fork
            begin
                uart_send_byte(8'h52); // 'R'
                uart_send_byte(8'h42); // addr = 0x42
            end
            begin
                #(BIT_PERIOD * 22);
                uart_receive_byte;
                check_byte(8'h5A, "Read after reset");
            end
        join

        #(BIT_PERIOD * 4);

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
        #5000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
