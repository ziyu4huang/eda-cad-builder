`timescale 1ns/1ps

module tb_apb_interconnect_4;

    reg clk, rst;
    reg [15:0] master_addr;
    reg [7:0]  master_wdata;
    reg master_write, master_sel, master_enable;
    wire [7:0] master_rdata;
    wire master_ready;

    apb_interconnect_4 uut (
        .clk(clk),
        .rst(rst),
        .master_addr(master_addr),
        .master_wdata(master_wdata),
        .master_write(master_write),
        .master_sel(master_sel),
        .master_enable(master_enable),
        .master_rdata(master_rdata),
        .master_ready(master_ready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // APB write transaction
    task apb_write;
        input [15:0] addr;
        input [7:0] wdata;
        begin
            // Setup phase
            master_addr = addr;
            master_wdata = wdata;
            master_write = 1;
            master_sel = 1;
            master_enable = 0;
            @(posedge clk); #1;
            // Access phase
            master_enable = 1;
            @(posedge clk); #1;
            // Wait for ready
            while (!master_ready) begin
                @(posedge clk); #1;
            end
            // Deassert
            master_sel = 0;
            master_enable = 0;
            master_write = 0;
            @(posedge clk); #1;
        end
    endtask

    // APB read transaction
    task apb_read;
        input [15:0] addr;
        output [7:0] rdata;
        begin
            // Setup phase
            master_addr = addr;
            master_write = 0;
            master_sel = 1;
            master_enable = 0;
            @(posedge clk); #1;
            // Access phase
            master_enable = 1;
            @(posedge clk); #1;
            // Wait for ready
            while (!master_ready) begin
                @(posedge clk); #1;
            end
            rdata = master_rdata;
            // Deassert
            master_sel = 0;
            master_enable = 0;
            @(posedge clk); #1;
        end
    endtask

    reg [7:0] rd;

    initial begin
        $display("Testing APB Interconnect with 4 Peripherals...");

        rst = 1; master_addr = 0; master_wdata = 0;
        master_write = 0; master_sel = 0; master_enable = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (master_ready === 1'b0 && master_rdata === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state", test_num);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 2: Write and read back from slave 0
        apb_write(16'h0000, 8'hA5);
        apb_read(16'h0000, rd);
        test_num = test_num + 1;
        if (rd === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 0 write/read - got %h expected A5", test_num, rd);
        end

        // Test 3: Write and read from slave 1
        apb_write(16'h1005, 8'h3C);
        apb_read(16'h1005, rd);
        test_num = test_num + 1;
        if (rd === 8'h3C) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 1 write/read - got %h expected 3C", test_num, rd);
        end

        // Test 4: Write and read from slave 2 (2-cycle access)
        apb_write(16'h200A, 8'h77);
        apb_read(16'h200A, rd);
        test_num = test_num + 1;
        if (rd === 8'h77) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 2 write/read - got %h expected 77", test_num, rd);
        end

        // Test 5: Write and read from slave 3 (2-cycle access)
        apb_write(16'h300F, 8'hBE);
        apb_read(16'h300F, rd);
        test_num = test_num + 1;
        if (rd === 8'hBE) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 3 write/read - got %h expected BE", test_num, rd);
        end

        // Test 6: Read from unmapped address returns 0xFF
        apb_read(16'h4000, rd);
        test_num = test_num + 1;
        if (rd === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Unmapped read - got %h expected FF", test_num, rd);
        end

        // Test 7: Different registers in same slave are independent
        apb_write(16'h0001, 8'h11);
        apb_write(16'h0002, 8'h22);
        apb_read(16'h0001, rd);
        test_num = test_num + 1;
        if (rd === 8'h11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 0 reg independence - got %h expected 11", test_num, rd);
        end

        apb_read(16'h0002, rd);
        test_num = test_num + 1;
        if (rd === 8'h22) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 0 reg 2 - got %h expected 22", test_num, rd);
        end

        // Test 8: Original slave 0 reg 0 still has A5
        apb_read(16'h0000, rd);
        test_num = test_num + 1;
        if (rd === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 0 reg 0 persistence - got %h expected A5", test_num, rd);
        end

        // Test 9: Overwrite and read
        apb_write(16'h1005, 8'hFF);
        apb_read(16'h1005, rd);
        test_num = test_num + 1;
        if (rd === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 1 overwrite - got %h expected FF", test_num, rd);
        end

        // Test 10: Read from slave 2 register that was not written (should be 0)
        apb_read(16'h2001, rd);
        test_num = test_num + 1;
        if (rd === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Slave 2 unwritten reg - got %h expected 00", test_num, rd);
        end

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
