`timescale 1ns/1ps

module tb_regfile_8x16;

    reg         clk;
    reg         rst;
    reg         we;
    reg  [2:0]  waddr;
    reg  [15:0] wdata;
    reg  [2:0]  raddr1, raddr2;
    wire [15:0] rdata1, rdata2;

    regfile_8x16 uut (
        .clk(clk), .rst(rst), .we(we),
        .waddr(waddr), .wdata(wdata),
        .raddr1(raddr1), .raddr2(raddr2),
        .rdata1(rdata1), .rdata2(rdata2)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task check_read;
        input [2:0]  ra1, ra2;
        input [15:0] exp1, exp2;
        begin
            test_num = test_num + 1;
            raddr1 = ra1; raddr2 = ra2;
            #1; // small combinational delay
            if (rdata1 !== exp1 || rdata2 !== exp2) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: raddr1=%0d raddr2=%0d | rdata1=%h (exp %h) rdata2=%h (exp %h)",
                         test_num, ra1, ra2, rdata1, exp1, rdata2, exp2);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task write_reg;
        input [2:0]  addr;
        input [15:0] data;
        begin
            we = 1; waddr = addr; wdata = data;
            @(posedge clk); #1;
            we = 0;
        end
    endtask

    initial begin
        $display("Testing Dual-Port Register File (8x16)...");

        // Initialize
        rst = 1; we = 0; waddr = 0; wdata = 0; raddr1 = 0; raddr2 = 0;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;

        // Test 1-2: After reset, all registers should be zero
        check_read(3'd0, 3'd1, 16'h0000, 16'h0000);
        check_read(3'd2, 3'd3, 16'h0000, 16'h0000);

        // Test 3: Write to R1, read back
        write_reg(3'd1, 16'hAAAA);
        check_read(3'd1, 3'd0, 16'hAAAA, 16'h0000);

        // Test 4: Write to R2, read R1 and R2 simultaneously
        write_reg(3'd2, 16'h5555);
        check_read(3'd1, 3'd2, 16'hAAAA, 16'h5555);

        // Test 5: Write to R0 should be ignored
        write_reg(3'd0, 16'hFFFF);
        check_read(3'd0, 3'd0, 16'h0000, 16'h0000);

        // Test 6-7: Write to all registers R1-R7
        write_reg(3'd3, 16'h1111);
        write_reg(3'd4, 16'h2222);
        write_reg(3'd5, 16'h3333);
        write_reg(3'd6, 16'h4444);
        write_reg(3'd7, 16'h5678);

        // Test 8-11: Read back all registers
        check_read(3'd0, 3'd1, 16'h0000, 16'hAAAA);
        check_read(3'd2, 3'd3, 16'h5555, 16'h1111);
        check_read(3'd4, 3'd5, 16'h2222, 16'h3333);
        check_read(3'd6, 3'd7, 16'h4444, 16'h5678);

        // Test 12: Read same register on both ports
        check_read(3'd5, 3'd5, 16'h3333, 16'h3333);

        // Test 13: Overwrite R1
        write_reg(3'd1, 16'hBEEF);
        check_read(3'd1, 3'd2, 16'hBEEF, 16'h5555);

        // Test 14: Write disabled - R3 should not change
        we = 0; waddr = 3'd3; wdata = 16'hDEAD;
        @(posedge clk); #1;
        check_read(3'd3, 3'd3, 16'h1111, 16'h1111);

        // Test 15: Write to R7, verify R0 still zero
        write_reg(3'd7, 16'hCAFE);
        check_read(3'd0, 3'd7, 16'h0000, 16'hCAFE);

        // Test 16-17: Rapid successive writes
        write_reg(3'd1, 16'h0001);
        write_reg(3'd1, 16'h0002);
        write_reg(3'd1, 16'h0003);
        check_read(3'd1, 3'd1, 16'h0003, 16'h0003);

        // Test 18: Write max value
        write_reg(3'd4, 16'hFFFF);
        check_read(3'd4, 3'd4, 16'hFFFF, 16'hFFFF);

        // Test 19: Write zero to non-zero register
        write_reg(3'd4, 16'h0000);
        check_read(3'd4, 3'd4, 16'h0000, 16'h0000);

        // Test 20: Reset clears everything
        write_reg(3'd1, 16'hDEAD);
        write_reg(3'd5, 16'hBEEF);
        rst = 1;
        @(posedge clk); @(posedge clk); #1;
        rst = 0;
        check_read(3'd1, 3'd5, 16'h0000, 16'h0000);
        check_read(3'd3, 3'd7, 16'h0000, 16'h0000);

        // Test 22: Write after reset works
        write_reg(3'd6, 16'h9999);
        check_read(3'd6, 3'd0, 16'h9999, 16'h0000);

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
