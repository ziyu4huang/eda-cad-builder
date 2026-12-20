`timescale 1ns/1ps

module tb_wb_master;

    reg clk, rst;
    reg start, rw, burst;
    reg [15:0] addr;
    reg [31:0] wdata;
    wire [31:0] rdata;
    wire done, busy;
    wire wb_cyc, wb_stb, wb_we;
    wire [15:0] wb_adr;
    wire [31:0] wb_dat_o;
    reg [31:0] wb_dat_i;
    reg wb_ack;
    wire [3:0] wb_sel;

    wb_master uut (
        .clk(clk), .rst(rst),
        .start(start), .rw(rw), .burst(burst),
        .addr(addr), .wdata(wdata),
        .rdata(rdata), .done(done), .busy(busy),
        .wb_cyc(wb_cyc), .wb_stb(wb_stb), .wb_we(wb_we),
        .wb_adr(wb_adr), .wb_dat_o(wb_dat_o),
        .wb_dat_i(wb_dat_i), .wb_ack(wb_ack),
        .wb_sel(wb_sel)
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

    initial begin
        $display("Testing Wishbone B4 Bus Master...");

        rst = 1; start = 0; rw = 0; burst = 0;
        addr = 0; wdata = 0; wb_dat_i = 0; wb_ack = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check(wb_cyc === 1'b0, "Reset: wb_cyc=0");
        check(wb_stb === 1'b0, "Reset: wb_stb=0");
        check(busy === 1'b0, "Reset: busy=0");
        check(done === 1'b0, "Reset: done=0");

        rst = 0;
        @(posedge clk); #1;

        // ---- Test: Single Write ----
        addr = 16'h0100; wdata = 32'hDEADBEEF; rw = 1; burst = 0; start = 1;
        @(posedge clk); #1;
        start = 0;
        check(wb_cyc === 1'b1, "Single Write: cyc asserted");
        check(wb_stb === 1'b1, "Single Write: stb asserted");
        check(wb_we === 1'b1, "Single Write: we=1");
        check(wb_adr === 16'h0100, "Single Write: adr correct");
        check(wb_dat_o === 32'hDEADBEEF, "Single Write: dat_o correct");
        check(wb_sel === 4'hF, "Single Write: sel=F");
        check(busy === 1'b1, "Single Write: busy=1");

        // Slave responds with ack after 1 cycle
        wb_ack = 1;
        @(posedge clk); #1;
        wb_ack = 0;

        // Should go to DONE state
        check(wb_cyc === 1'b0, "Single Write: cyc deasserted after ack");
        check(wb_stb === 1'b0, "Single Write: stb deasserted after ack");

        @(posedge clk); #1;
        check(done === 1'b1, "Single Write: done pulsed");
        check(busy === 1'b0, "Single Write: busy cleared");

        @(posedge clk); #1;
        check(done === 1'b0, "Single Write: done cleared next cycle");

        // ---- Test: Single Read ----
        addr = 16'h0200; rw = 0; burst = 0; start = 1;
        @(posedge clk); #1;
        start = 0;
        check(wb_cyc === 1'b1, "Single Read: cyc asserted");
        check(wb_we === 1'b0, "Single Read: we=0");
        check(wb_adr === 16'h0200, "Single Read: adr correct");

        // Slave takes 2 cycles to respond
        @(posedge clk); #1;
        check(wb_stb === 1'b1, "Single Read: stb held");

        wb_dat_i = 32'h12345678;
        wb_ack = 1;
        @(posedge clk); #1;
        wb_ack = 0;

        check(wb_cyc === 1'b0, "Single Read: cyc deasserted");

        @(posedge clk); #1;
        check(done === 1'b1, "Single Read: done pulsed");
        check(rdata === 32'h12345678, "Single Read: rdata captured");

        @(posedge clk); #1;

        // ---- Test: 4-Beat Burst Write ----
        addr = 16'h1000; wdata = 32'hAAAA0000; rw = 1; burst = 1; start = 1;
        @(posedge clk); #1;
        start = 0;
        check(wb_cyc === 1'b1, "Burst Write: cyc asserted");
        check(wb_stb === 1'b1, "Burst Write: stb asserted");
        check(wb_adr === 16'h1000, "Burst Write beat0: adr=0x1000");
        check(busy === 1'b1, "Burst Write: busy=1");

        // Beat 0 ack
        wb_ack = 1;
        @(posedge clk); #1;
        check(wb_cyc === 1'b1, "Burst Write: cyc still asserted");
        check(wb_adr === 16'h1004, "Burst Write beat1: adr=0x1004");

        // Beat 1 ack
        @(posedge clk); #1;
        check(wb_adr === 16'h1008, "Burst Write beat2: adr=0x1008");

        // Beat 2 ack
        @(posedge clk); #1;
        check(wb_adr === 16'h100C, "Burst Write beat3: adr=0x100C");

        // Beat 3 ack - last beat
        @(posedge clk); #1;
        wb_ack = 0;
        check(wb_cyc === 1'b0, "Burst Write: cyc deasserted after 4 beats");

        @(posedge clk); #1;
        check(done === 1'b1, "Burst Write: done pulsed");
        check(busy === 1'b0, "Burst Write: busy cleared");

        @(posedge clk); #1;

        // ---- Test: 4-Beat Burst Read ----
        addr = 16'h2000; rw = 0; burst = 1; start = 1;
        @(posedge clk); #1;
        start = 0;
        check(wb_cyc === 1'b1, "Burst Read: cyc asserted");
        check(wb_we === 1'b0, "Burst Read: we=0");

        // Beat 0 ack
        wb_dat_i = 32'hAAAA_0000;
        wb_ack = 1;
        @(posedge clk); #1;

        // Beat 1 ack
        wb_dat_i = 32'hBBBB_1111;
        @(posedge clk); #1;

        // Beat 2 ack
        wb_dat_i = 32'hCCCC_2222;
        @(posedge clk); #1;

        // Beat 3 ack - last
        wb_dat_i = 32'hDDDD_3333;
        @(posedge clk); #1;
        wb_ack = 0;

        check(wb_cyc === 1'b0, "Burst Read: cyc deasserted");

        @(posedge clk); #1;
        check(done === 1'b1, "Burst Read: done pulsed");
        // rdata should have last beat value
        check(rdata === 32'hDDDD_3333, "Burst Read: rdata = last beat");

        @(posedge clk); #1;

        // ---- Test: Burst with delayed ack ----
        addr = 16'h3000; rw = 0; burst = 1; start = 1;
        @(posedge clk); #1;
        start = 0;

        // No ack for 2 cycles
        @(posedge clk); #1;
        check(wb_stb === 1'b1, "Delayed burst: stb held");
        @(posedge clk); #1;

        // Now ack beat 0
        wb_dat_i = 32'h11111111;
        wb_ack = 1;
        @(posedge clk); #1;

        // Ack beats 1-3 immediately
        wb_dat_i = 32'h22222222;
        @(posedge clk); #1;
        wb_dat_i = 32'h33333333;
        @(posedge clk); #1;
        wb_dat_i = 32'h44444444;
        @(posedge clk); #1;
        wb_ack = 0;

        @(posedge clk); #1;
        check(done === 1'b1, "Delayed burst: done");
        check(rdata === 32'h44444444, "Delayed burst: rdata correct");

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
