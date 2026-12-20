`timescale 1ns/1ps

module tb_axi_lite_master;

    reg clk;
    reg rst;
    reg start, rw;
    reg [31:0] addr, wdata_cmd;
    wire [31:0] rdata;
    wire done;

    // AXI signals
    wire [31:0] awaddr;
    wire awvalid;
    reg awready;
    wire [31:0] m_wdata;
    wire [3:0] wstrb;
    wire wvalid;
    reg wready;
    reg [1:0] bresp;
    reg bvalid;
    wire bready;
    wire [31:0] araddr;
    wire arvalid;
    reg arready;
    reg [31:0] m_rdata;
    reg [1:0] rresp;
    reg rvalid;
    wire rready;

    axi_lite_master uut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .rw(rw),
        .addr(addr),
        .wdata(wdata_cmd),
        .rdata(rdata),
        .done(done),
        .awaddr(awaddr),
        .awvalid(awvalid),
        .awready(awready),
        .m_wdata(m_wdata),
        .wstrb(wstrb),
        .wvalid(wvalid),
        .wready(wready),
        .bresp(bresp),
        .bvalid(bvalid),
        .bready(bready),
        .araddr(araddr),
        .arvalid(arvalid),
        .arready(arready),
        .m_rdata(m_rdata),
        .rresp(rresp),
        .rvalid(rvalid),
        .rready(rready)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [63:0] actual;
        input [63:0] expected;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %0h, expected %0h",
                         test_num, desc, actual, expected);
            end
        end
    endtask

    initial begin
        $display("Testing AXI4-Lite Master...");

        // Initialize
        rst = 1; start = 0; rw = 0; addr = 0; wdata_cmd = 0;
        awready = 0; wready = 0; bresp = 2'b00; bvalid = 0;
        arready = 0; m_rdata = 0; rresp = 2'b00; rvalid = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({63'd0, done}, {63'd0, 1'b0}, "Reset: done=0");
        check({63'd0, awvalid}, {63'd0, 1'b0}, "Reset: awvalid=0");
        check({63'd0, wvalid}, {63'd0, 1'b0}, "Reset: wvalid=0");
        check({63'd0, arvalid}, {63'd0, 1'b0}, "Reset: arvalid=0");
        check({63'd0, bready}, {63'd0, 1'b0}, "Reset: bready=0");
        check({63'd0, rready}, {63'd0, 1'b0}, "Reset: rready=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test: Write transaction with immediate ready ===
        addr = 32'hDEAD_0000; wdata_cmd = 32'hCAFE_BABE; rw = 1; start = 1;
        @(posedge clk);
        #1;
        start = 0;
        // Check awvalid and wvalid asserted
        check({63'd0, awvalid}, {63'd0, 1'b1}, "Wr1: awvalid=1");
        check({63'd0, wvalid}, {63'd0, 1'b1}, "Wr1: wvalid=1");
        check({32'd0, awaddr}, {32'd0, 32'hDEAD_0000}, "Wr1: awaddr");
        check({32'd0, m_wdata}, {32'd0, 32'hCAFE_BABE}, "Wr1: m_wdata");
        check({60'd0, wstrb}, {60'd0, 4'b1111}, "Wr1: wstrb=0xF");

        // Slave accepts both address and data immediately
        awready = 1; wready = 1;
        @(posedge clk);
        #1;
        awready = 0; wready = 0;
        // awvalid and wvalid should deassert, bready asserted
        check({63'd0, awvalid}, {63'd0, 1'b0}, "Wr1: awvalid deasserted");
        check({63'd0, wvalid}, {63'd0, 1'b0}, "Wr1: wvalid deasserted");
        check({63'd0, bready}, {63'd0, 1'b1}, "Wr1: bready=1");

        // Send write response
        bvalid = 1; bresp = 2'b00;
        @(posedge clk);
        #1;
        bvalid = 0;
        check({63'd0, done}, {63'd0, 1'b1}, "Wr1: done=1");
        check({63'd0, bready}, {63'd0, 1'b0}, "Wr1: bready deasserted");

        @(posedge clk);
        #1;
        check({63'd0, done}, {63'd0, 1'b0}, "Wr1: done only 1 cycle");

        // === Test: Read transaction with immediate ready ===
        addr = 32'h0000_1234; rw = 0; start = 1;
        @(posedge clk);
        #1;
        start = 0;
        check({63'd0, arvalid}, {63'd0, 1'b1}, "Rd1: arvalid=1");
        check({32'd0, araddr}, {32'd0, 32'h0000_1234}, "Rd1: araddr");

        arready = 1;
        @(posedge clk);
        #1;
        arready = 0;
        check({63'd0, arvalid}, {63'd0, 1'b0}, "Rd1: arvalid deasserted");
        check({63'd0, rready}, {63'd0, 1'b1}, "Rd1: rready=1");

        m_rdata = 32'h1234_5678; rvalid = 1;
        @(posedge clk);
        #1;
        rvalid = 0;
        check({63'd0, done}, {63'd0, 1'b1}, "Rd1: done=1");
        check({32'd0, rdata}, {32'd0, 32'h1234_5678}, "Rd1: rdata captured");
        check({63'd0, rready}, {63'd0, 1'b0}, "Rd1: rready deasserted");

        @(posedge clk);
        #1;
        check({63'd0, done}, {63'd0, 1'b0}, "Rd1: done only 1 cycle");

        // === Test: Write with delayed awready ===
        addr = 32'hAAAA_BBBB; wdata_cmd = 32'h1111_2222; rw = 1; start = 1;
        @(posedge clk);
        #1;
        start = 0;

        // Only wready first
        wready = 1;
        @(posedge clk);
        #1;
        wready = 0;
        // wvalid should deassert but awvalid stays
        check({63'd0, awvalid}, {63'd0, 1'b1}, "Wr2: awvalid still asserted");

        // Delay, then awready
        @(posedge clk);
        #1;
        awready = 1;
        @(posedge clk);
        #1;
        awready = 0;
        check({63'd0, awvalid}, {63'd0, 1'b0}, "Wr2: awvalid deasserted");
        check({63'd0, bready}, {63'd0, 1'b1}, "Wr2: bready=1");

        // Delayed write response
        @(posedge clk); @(posedge clk);
        #1;
        bvalid = 1;
        @(posedge clk);
        #1;
        bvalid = 0;
        check({63'd0, done}, {63'd0, 1'b1}, "Wr2: done=1");

        @(posedge clk);
        #1;

        // === Test: Read with delayed arready ===
        addr = 32'hFFFF_0000; rw = 0; start = 1;
        @(posedge clk);
        #1;
        start = 0;
        check({63'd0, arvalid}, {63'd0, 1'b1}, "Rd2: arvalid=1");

        // Delay arready by 3 cycles
        @(posedge clk); #1;
        @(posedge clk); #1;
        check({63'd0, arvalid}, {63'd0, 1'b1}, "Rd2: arvalid held");

        arready = 1;
        @(posedge clk);
        #1;
        arready = 0;
        check({63'd0, arvalid}, {63'd0, 1'b0}, "Rd2: arvalid deasserted");
        check({63'd0, rready}, {63'd0, 1'b1}, "Rd2: rready=1");

        // Delay rvalid
        @(posedge clk); @(posedge clk);
        #1;
        m_rdata = 32'hBEEF_CAFE; rvalid = 1;
        @(posedge clk);
        #1;
        rvalid = 0;
        check({63'd0, done}, {63'd0, 1'b1}, "Rd2: done=1");
        check({32'd0, rdata}, {32'd0, 32'hBEEF_CAFE}, "Rd2: rdata");

        @(posedge clk);
        #1;

        // === Test: Write with simultaneous aw+w ready, immediate bresp ===
        addr = 32'h0000_0004; wdata_cmd = 32'h0000_00FF; rw = 1; start = 1;
        awready = 1; wready = 1;
        @(posedge clk);
        #1;
        start = 0; awready = 0; wready = 0;
        // Need to wait one more cycle because start is captured, then aw/w asserted,
        // then on next cycle aw/wready handshake completes
        // Actually awready was high at same time as start, but awvalid goes high this cycle
        // So the handshake happens next cycle check
        check({63'd0, awvalid}, {63'd0, 1'b1}, "Wr3: awvalid asserted with start");
        check({63'd0, wvalid}, {63'd0, 1'b1}, "Wr3: wvalid asserted with start");

        // awready and wready were already high when awvalid rose
        // The handshake should complete on the next clock edge
        awready = 1; wready = 1;
        @(posedge clk);
        #1;
        awready = 0; wready = 0;
        check({63'd0, bready}, {63'd0, 1'b1}, "Wr3: bready after aw+w done");

        bvalid = 1;
        @(posedge clk);
        #1;
        bvalid = 0;
        check({63'd0, done}, {63'd0, 1'b1}, "Wr3: done=1 fast write");

        @(posedge clk);
        #1;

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
