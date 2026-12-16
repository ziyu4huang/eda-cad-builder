`timescale 1ns/1ps

module tb_mpu_4region;

    reg clk, rst;
    reg [3:0]  cfg_addr;
    reg [31:0] cfg_data;
    reg cfg_we;
    reg [15:0] check_addr;
    reg check_write, check_priv;
    wire access_ok, violation;

    mpu_4region uut (
        .clk(clk), .rst(rst),
        .cfg_addr(cfg_addr), .cfg_data(cfg_data), .cfg_we(cfg_we),
        .check_addr(check_addr), .check_write(check_write), .check_priv(check_priv),
        .access_ok(access_ok), .violation(violation)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task cfg_write;
        input [3:0] addr;
        input [31:0] data;
        begin
            cfg_addr = addr;
            cfg_data = data;
            cfg_we = 1;
            @(posedge clk); #1;
            cfg_we = 0;
        end
    endtask

    task check_access;
        input [15:0] addr;
        input wr;
        input priv;
        input exp_ok;
        input exp_viol;
        input [255:0] desc;
        begin
            check_addr = addr;
            check_write = wr;
            check_priv = priv;
            #1; // combinational settle
            test_num = test_num + 1;
            if (access_ok === exp_ok && violation === exp_viol) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - access_ok=%b(exp %b), violation=%b(exp %b)",
                    test_num, desc, access_ok, exp_ok, violation, exp_viol);
            end
        end
    endtask

    initial begin
        $display("Testing Memory Protection Unit...");

        rst = 1; cfg_addr = 0; cfg_data = 0; cfg_we = 0;
        check_addr = 0; check_write = 0; check_priv = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state - no regions enabled
        check_access(16'h0000, 0, 0, 1'b0, 1'b0, "No regions enabled");

        rst = 0;
        @(posedge clk); #1;

        // Configure Region 0: base=0x1000, size=0x1000 (0x1000-0x1FFF)
        // Permissions: enable, read, write, not priv-only -> ctrl = 4'b0111 = 7
        cfg_write(4'd0, 32'h0000_1000); // base = 0x1000
        cfg_write(4'd1, 32'h0000_1000); // size = 0x1000
        cfg_write(4'd2, 32'h0000_0007); // enable, read, write

        // Test 2: Read from region 0 - should succeed
        check_access(16'h1000, 0, 0, 1'b1, 1'b0, "Region 0 read ok");

        // Test 3: Write to region 0 - should succeed
        check_access(16'h1500, 1, 0, 1'b1, 1'b0, "Region 0 write ok");

        // Test 4: Access outside region 0 - violation (enabled regions exist but no match)
        check_access(16'h0500, 0, 0, 1'b0, 1'b0, "Outside all regions no match");

        // Test 5: Access at region boundary (last valid addr)
        check_access(16'h1FFF, 0, 0, 1'b1, 1'b0, "Region 0 last byte read");

        // Test 6: Access just past region boundary
        check_access(16'h2000, 0, 0, 1'b0, 1'b0, "Past region 0 end");

        // Configure Region 1: base=0x2000, size=0x0100, read-only, priv-only
        // ctrl = 4'b1011 = 0xB (enable=1, read=1, write=0, priv_only=1)
        cfg_write(4'd3, 32'h0000_2000); // base
        cfg_write(4'd4, 32'h0000_0100); // size
        cfg_write(4'd5, 32'h0000_000B); // ctrl

        // Test 7: Privileged read from region 1 - ok
        check_access(16'h2050, 0, 1, 1'b1, 1'b0, "Region 1 priv read ok");

        // Test 8: Unprivileged read from region 1 - violation (priv only)
        check_access(16'h2050, 0, 0, 1'b0, 1'b1, "Region 1 unpriv read denied");

        // Test 9: Privileged write to region 1 - violation (read only)
        check_access(16'h2050, 1, 1, 1'b0, 1'b1, "Region 1 priv write denied (read-only)");

        // Test 10: Unprivileged write to region 1 - violation
        check_access(16'h2050, 1, 0, 1'b0, 1'b1, "Region 1 unpriv write denied");

        // Configure Region 2: overlapping with region 0, different permissions
        // base=0x1800, size=0x0800, write-only, not priv
        // ctrl = 4'b0101 = 5 (enable=1, read=0, write=1, priv_only=0)
        cfg_write(4'd6, 32'h0000_1800); // base
        cfg_write(4'd7, 32'h0000_0800); // size
        cfg_write(4'd8, 32'h0000_0005); // ctrl

        // Test 11: Read from 0x1900 - matches Region 0 (read ok) AND Region 2 (read denied)
        // Any grant = ok
        check_access(16'h1900, 0, 0, 1'b1, 1'b0, "Overlap: Region 0 grants read");

        // Test 12: Write to 0x1900 - matches both, both allow write
        check_access(16'h1900, 1, 0, 1'b1, 1'b0, "Overlap: both grant write");

        // Now disable region 0's write permission
        cfg_write(4'd2, 32'h0000_0003); // enable, read only (no write)

        // Test 13: Write to 0x1900 - Region 0 denies write, Region 2 grants write
        check_access(16'h1900, 1, 0, 1'b1, 1'b0, "Overlap: Region 2 grants write");

        // Test 14: Read from 0x1900 - Region 0 grants read, Region 2 denies
        check_access(16'h1900, 0, 0, 1'b1, 1'b0, "Overlap: Region 0 grants read after mod");

        // Disable all regions
        cfg_write(4'd2,  32'h0000_0000);
        cfg_write(4'd5,  32'h0000_0000);
        cfg_write(4'd8,  32'h0000_0000);
        cfg_write(4'd11, 32'h0000_0000);

        // Test 15: No regions enabled - no violation
        check_access(16'h1000, 0, 0, 1'b0, 1'b0, "All disabled - no check");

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
