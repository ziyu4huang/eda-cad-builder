`timescale 1ns/1ps

module tb_mem_arbiter_2port;

    reg clk, rst;
    reg req_a, rw_a;
    reg [15:0] addr_a;
    reg [7:0] wdata_a;
    wire [7:0] rdata_a;
    wire ready_a;

    reg req_b, rw_b;
    reg [15:0] addr_b;
    reg [7:0] wdata_b;
    wire [7:0] rdata_b;
    wire ready_b;

    wire [15:0] mem_addr;
    wire [7:0] mem_wdata;
    reg [7:0] mem_rdata;
    wire mem_we, mem_re;

    // Simple memory model
    reg [7:0] memory [0:255];

    mem_arbiter_2port uut (
        .clk(clk), .rst(rst),
        .req_a(req_a), .rw_a(rw_a), .addr_a(addr_a), .wdata_a(wdata_a),
        .rdata_a(rdata_a), .ready_a(ready_a),
        .req_b(req_b), .rw_b(rw_b), .addr_b(addr_b), .wdata_b(wdata_b),
        .rdata_b(rdata_b), .ready_b(ready_b),
        .mem_addr(mem_addr), .mem_wdata(mem_wdata), .mem_rdata(mem_rdata),
        .mem_we(mem_we), .mem_re(mem_re)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    // Memory model: respond combinationally
    always @(*) begin
        mem_rdata = memory[mem_addr[7:0]];
    end

    // Memory write on clock edge
    always @(posedge clk) begin
        if (mem_we) begin
            memory[mem_addr[7:0]] <= mem_wdata;
        end
    end

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer i;

    task check;
        input exp_ready_a;
        input exp_ready_b;
        input [7:0] exp_rdata_a;
        input [7:0] exp_rdata_b;
        input check_rdata_a;
        input check_rdata_b;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (ready_a !== exp_ready_a || ready_b !== exp_ready_b ||
                (check_rdata_a && rdata_a !== exp_rdata_a) ||
                (check_rdata_b && rdata_b !== exp_rdata_b)) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  ready_a=%b (exp %b) ready_b=%b (exp %b) rdata_a=%h (exp %h) rdata_b=%h (exp %h)",
                         ready_a, exp_ready_a, ready_b, exp_ready_b, rdata_a, exp_rdata_a, rdata_b, exp_rdata_b);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing 2-Port Memory Arbiter...");

        // Initialize memory
        for (i = 0; i < 256; i = i + 1)
            memory[i] = i[7:0];

        rst = 1; req_a = 0; rw_a = 0; addr_a = 0; wdata_a = 0;
        req_b = 0; rw_b = 0; addr_b = 0; wdata_b = 0;

        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;

        // Test 1: No requests - idle
        @(posedge clk); #1;
        check(1'b0, 1'b0, 8'h0, 8'h0, 1'b0, 1'b0, "Idle state");

        // Test 2: Port A read from addr 0x05 (should get 0x05)
        req_a = 1; rw_a = 0; addr_a = 16'h0005;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h05, 8'h00, 1'b1, 1'b0, "Port A read addr 5");
        req_a = 0;

        // Test 3: Port B read from addr 0x0A
        @(posedge clk); #1;
        req_b = 1; rw_b = 0; addr_b = 16'h000A;
        @(posedge clk); #1;
        check(1'b0, 1'b1, 8'h00, 8'h0A, 1'b0, 1'b1, "Port B read addr 10");
        req_b = 0;

        // Test 4: Port A write 0xAA to addr 0x20
        @(posedge clk); #1;
        req_a = 1; rw_a = 1; addr_a = 16'h0020; wdata_a = 8'hAA;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h00, 8'h00, 1'b0, 1'b0, "Port A write 0xAA to addr 0x20");
        req_a = 0;

        // Test 5: Port A read back from addr 0x20 - should get 0xAA
        @(posedge clk); #1;
        req_a = 1; rw_a = 0; addr_a = 16'h0020;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'hAA, 8'h00, 1'b1, 1'b0, "Port A read back 0xAA from addr 0x20");
        req_a = 0;

        // Test 6-7: Both request simultaneously, A was last served, B should go first
        @(posedge clk); #1;
        req_a = 1; rw_a = 0; addr_a = 16'h0001;
        req_b = 1; rw_b = 0; addr_b = 16'h0002;
        @(posedge clk); #1;
        // last_served was A (from test 5), so B should be served first
        check(1'b0, 1'b1, 8'h00, 8'h02, 1'b0, 1'b1, "Contention: B served first (A was last)");

        // Test 7: Now A should be served (B was last served)
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h01, 8'h00, 1'b1, 1'b0, "Contention: A served next");
        req_a = 0; req_b = 0;

        // Test 8: Alternating fairness - both request again
        @(posedge clk); #1;
        req_a = 1; rw_a = 0; addr_a = 16'h0003;
        req_b = 1; rw_b = 0; addr_b = 16'h0004;
        @(posedge clk); #1;
        // A was last served, so B goes first
        check(1'b0, 1'b1, 8'h00, 8'h04, 1'b0, 1'b1, "Fairness round 2: B first");
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h03, 8'h00, 1'b1, 1'b0, "Fairness round 2: A next");
        req_a = 0; req_b = 0;

        // Test 10: Port B write then read
        @(posedge clk); #1;
        req_b = 1; rw_b = 1; addr_b = 16'h0030; wdata_b = 8'hBB;
        @(posedge clk); #1;
        check(1'b0, 1'b1, 8'h00, 8'h00, 1'b0, 1'b0, "Port B write 0xBB to addr 0x30");
        req_b = 0;

        @(posedge clk); #1;
        req_b = 1; rw_b = 0; addr_b = 16'h0030;
        @(posedge clk); #1;
        check(1'b0, 1'b1, 8'h00, 8'hBB, 1'b0, 1'b1, "Port B read back 0xBB from addr 0x30");
        req_b = 0;

        // Test 12: Reset clears everything
        @(posedge clk); #1;
        rst = 1;
        @(posedge clk); #1;
        check(1'b0, 1'b0, 8'h00, 8'h00, 1'b0, 1'b0, "Reset clears outputs");
        rst = 0;

        // Test 13: After reset, A has default priority
        @(posedge clk); #1;
        req_a = 1; rw_a = 0; addr_a = 16'h0007;
        req_b = 1; rw_b = 0; addr_b = 16'h0008;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h07, 8'h00, 1'b1, 1'b0, "After reset: A has default priority");
        @(posedge clk); #1;
        check(1'b0, 1'b1, 8'h00, 8'h08, 1'b0, 1'b1, "After reset: B served second");
        req_a = 0; req_b = 0;

        // Test 15: Continuous single-port access
        @(posedge clk); #1;
        req_a = 1; rw_a = 0; addr_a = 16'h0010;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h10, 8'h00, 1'b1, 1'b0, "Continuous A access cycle 1");
        addr_a = 16'h0011;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h11, 8'h00, 1'b1, 1'b0, "Continuous A access cycle 2");
        addr_a = 16'h0012;
        @(posedge clk); #1;
        check(1'b1, 1'b0, 8'h12, 8'h00, 1'b1, 1'b0, "Continuous A access cycle 3");
        req_a = 0;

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
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
