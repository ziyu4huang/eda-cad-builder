`timescale 1ns/1ps

module tb_sync_ram_32x8;

    reg        clk;
    reg        we;
    reg  [4:0] addr;
    reg  [7:0] din;
    wire [7:0] dout;

    sync_ram_32x8 uut (
        .clk(clk), .we(we), .addr(addr), .din(din), .dout(dout)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task write_mem;
        input [4:0] a;
        input [7:0] d;
        begin
            we = 1; addr = a; din = d;
            @(posedge clk); #1;
            we = 0;
        end
    endtask

    task read_and_check;
        input [4:0] a;
        input [7:0] exp;
        begin
            test_num = test_num + 1;
            we = 0; addr = a;
            @(posedge clk); #1; // dout available after this edge
            if (dout !== exp) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: addr=%0d dout=%h exp=%h", test_num, a, dout, exp);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Single-Port Synchronous RAM (32x8)...");

        we = 0; addr = 0; din = 0;
        @(posedge clk); #1;

        // Write to address 0
        write_mem(5'd0, 8'hAA);
        // Read back from address 0
        read_and_check(5'd0, 8'hAA);

        // Write to address 1
        write_mem(5'd1, 8'h55);
        read_and_check(5'd1, 8'h55);

        // Address 0 still holds value
        read_and_check(5'd0, 8'hAA);

        // Write to multiple addresses
        write_mem(5'd2,  8'h01);
        write_mem(5'd3,  8'h02);
        write_mem(5'd4,  8'h03);
        write_mem(5'd5,  8'h04);
        write_mem(5'd10, 8'hFF);
        write_mem(5'd15, 8'hDE);
        write_mem(5'd20, 8'hAD);
        write_mem(5'd25, 8'hBE);
        write_mem(5'd31, 8'hEF);

        // Read them all back
        read_and_check(5'd2,  8'h01);
        read_and_check(5'd3,  8'h02);
        read_and_check(5'd4,  8'h03);
        read_and_check(5'd5,  8'h04);
        read_and_check(5'd10, 8'hFF);
        read_and_check(5'd15, 8'hDE);
        read_and_check(5'd20, 8'hAD);
        read_and_check(5'd25, 8'hBE);
        read_and_check(5'd31, 8'hEF);

        // Overwrite address 0
        write_mem(5'd0, 8'h77);
        read_and_check(5'd0, 8'h77);

        // Overwrite address 31
        write_mem(5'd31, 8'h88);
        read_and_check(5'd31, 8'h88);

        // Write 0x00 to an address
        write_mem(5'd10, 8'h00);
        read_and_check(5'd10, 8'h00);

        // Write max value
        write_mem(5'd7, 8'hFF);
        read_and_check(5'd7, 8'hFF);

        // Verify other addresses not corrupted
        read_and_check(5'd1, 8'h55);
        read_and_check(5'd3, 8'h02);
        read_and_check(5'd20, 8'hAD);

        // Write-then-read same address (write at one edge, read next edge)
        // The read_and_check does this already, but let's be explicit:
        // Write at posedge, then on next posedge the read captures new data
        we = 1; addr = 5'd12; din = 8'hCC;
        @(posedge clk); #1;
        we = 0; addr = 5'd12;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (dout !== 8'hCC) begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: write-then-read addr=12 dout=%h exp=CC", test_num, dout);
        end else begin
            pass_count = pass_count + 1;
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

endmodule
