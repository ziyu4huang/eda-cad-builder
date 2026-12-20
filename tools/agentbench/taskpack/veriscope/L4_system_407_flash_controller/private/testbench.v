`timescale 1ns/1ps

module tb_flash_ctrl;

    reg clk;
    reg rst;
    reg [1:0] cmd;
    reg [15:0] addr;
    reg [7:0] wdata;
    wire [7:0] rdata;
    wire busy;
    wire done;

    flash_ctrl uut (
        .clk(clk),
        .rst(rst),
        .cmd(cmd),
        .addr(addr),
        .wdata(wdata),
        .rdata(rdata),
        .busy(busy),
        .done(done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_rdata;
        input [7:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (rdata === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - rdata=%h (exp %h)", test_num, desc, rdata, expected);
            end
        end
    endtask

    task check_signal;
        input val;
        input expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (val === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)", test_num, desc, val, expected);
            end
        end
    endtask

    // Wait for done pulse
    task wait_done;
        integer timeout;
        begin
            timeout = 0;
            while (!done && timeout < 50) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            if (timeout >= 50) begin
                $display("[FAIL] Timeout waiting for done");
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Flash Controller...");

        rst = 1; cmd = 2'b00; addr = 16'd0; wdata = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // After reset: busy=0, done=0
        check_signal(busy, 1'b0, "Reset: busy=0");
        check_signal(done, 1'b0, "Reset: done=0");

        rst = 0;
        @(posedge clk); #1;

        // Test 1: Read erased memory (should be 0xFF)
        cmd = 2'b01; addr = 16'd0;
        @(posedge clk); #1;
        cmd = 2'b00; // NOP
        check_signal(busy, 1'b1, "Read cmd: busy=1");

        wait_done;
        check_rdata(8'hFF, "Read addr 0: erased = 0xFF");
        check_signal(busy, 1'b0, "Read complete: busy=0");

        @(posedge clk); #1;
        // done should be deasserted now
        check_signal(done, 1'b0, "Done deasserted after 1 cycle");

        // Test 2: Write 0xA5 to addr 0 (AND with 0xFF -> 0xA5)
        cmd = 2'b10; addr = 16'd0; wdata = 8'hA5;
        @(posedge clk); #1;
        cmd = 2'b00;
        check_signal(busy, 1'b1, "Write cmd: busy=1");

        wait_done;
        check_signal(busy, 1'b0, "Write complete: busy=0");

        @(posedge clk); #1;

        // Test 3: Read back addr 0 (should be 0xA5)
        cmd = 2'b01; addr = 16'd0;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'hA5, "Read addr 0 after write: 0xA5");

        @(posedge clk); #1;

        // Test 4: Write again to addr 0 with 0x0F (AND: 0xA5 & 0x0F = 0x05)
        cmd = 2'b10; addr = 16'd0; wdata = 8'h0F;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        // Read back
        cmd = 2'b01; addr = 16'd0;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'h05, "NOR flash AND-write: 0xA5 & 0x0F = 0x05");

        @(posedge clk); #1;

        // Test 5: Write to different address
        cmd = 2'b10; addr = 16'd10; wdata = 8'h42;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        cmd = 2'b01; addr = 16'd10;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'h42, "Write/read addr 10: 0x42");

        @(posedge clk); #1;

        // Test 6: Erase sector 0 (addr 0-15)
        cmd = 2'b11; addr = 16'd0;
        @(posedge clk); #1;
        cmd = 2'b00;
        check_signal(busy, 1'b1, "Erase cmd: busy=1");

        wait_done;
        check_signal(busy, 1'b0, "Erase complete: busy=0");

        @(posedge clk); #1;

        // Read addr 0 (should be 0xFF after erase)
        cmd = 2'b01; addr = 16'd0;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'hFF, "After erase sector 0: addr 0 = 0xFF");

        @(posedge clk); #1;

        // Read addr 10 (in sector 0, should also be 0xFF)
        cmd = 2'b01; addr = 16'd10;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'hFF, "After erase sector 0: addr 10 = 0xFF");

        @(posedge clk); #1;

        // Test 7: Write to addr in sector 1 (addr 16), erase sector 0, verify sector 1 unaffected
        cmd = 2'b10; addr = 16'd20; wdata = 8'hBE;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        // Write something to sector 0
        cmd = 2'b10; addr = 16'd5; wdata = 8'h12;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        // Erase sector 0
        cmd = 2'b11; addr = 16'd5;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        // Read addr 20 (sector 1, should still be 0xBE)
        cmd = 2'b01; addr = 16'd20;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'hBE, "Erase sector 0 doesn't affect sector 1: addr 20=0xBE");

        @(posedge clk); #1;

        // Read addr 5 (sector 0, should be 0xFF after erase)
        cmd = 2'b01; addr = 16'd5;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        check_rdata(8'hFF, "Sector 0 erased: addr 5 = 0xFF");

        @(posedge clk); #1;

        // Test 8: Commands ignored while busy
        cmd = 2'b10; addr = 16'd100; wdata = 8'hAA;
        @(posedge clk); #1;
        cmd = 2'b00;
        // Issue another write while first is still in progress
        @(posedge clk); #1;
        cmd = 2'b10; addr = 16'd200; wdata = 8'h55;
        @(posedge clk); #1;
        cmd = 2'b00;

        wait_done;
        @(posedge clk); #1;

        // Read addr 100 (should be 0xAA)
        cmd = 2'b01; addr = 16'd100;
        @(posedge clk); #1;
        cmd = 2'b00;
        wait_done;
        check_rdata(8'hAA, "First write addr 100 = 0xAA");

        @(posedge clk); #1;

        // Read addr 200 (should be 0xFF since the second cmd was ignored)
        cmd = 2'b01; addr = 16'd200;
        @(posedge clk); #1;
        cmd = 2'b00;
        wait_done;
        check_rdata(8'hFF, "Second cmd ignored while busy: addr 200 = 0xFF");

        @(posedge clk); #1;

        // Test 9: NOP doesn't trigger anything
        cmd = 2'b00; addr = 16'd0; wdata = 8'd0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal(busy, 1'b0, "NOP: busy stays 0");
        check_signal(done, 1'b0, "NOP: done stays 0");

        // Test 10: Read from high address (addr 255)
        cmd = 2'b01; addr = 16'd255;
        @(posedge clk); #1;
        cmd = 2'b00;
        wait_done;
        check_rdata(8'hFF, "Read addr 255: erased = 0xFF");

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
