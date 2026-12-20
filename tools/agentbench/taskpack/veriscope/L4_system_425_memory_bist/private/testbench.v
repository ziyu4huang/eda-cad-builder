`timescale 1ns/1ps

module tb_mem_bist;

    reg clk, rst;
    reg start;
    wire pass_out, fail_out, done, busy;
    wire [3:0] mem_addr;
    wire [7:0] mem_data_wr;
    wire [7:0] mem_data_rd;
    wire mem_we, mem_re;

    mem_bist uut (
        .clk(clk), .rst(rst),
        .start(start),
        .pass(pass_out), .fail(fail_out), .done(done), .busy(busy),
        .mem_addr(mem_addr), .mem_data_wr(mem_data_wr),
        .mem_data_rd(mem_data_rd),
        .mem_we(mem_we), .mem_re(mem_re)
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

    // Good SRAM model (16x8)
    // Write: synchronous on posedge clk when mem_we
    // Read: 1-cycle latency (register addr on mem_re, data valid next cycle)
    reg [7:0] good_mem [0:15];
    reg [7:0] rd_data_reg;
    reg [3:0] rd_addr_latched;
    reg rd_pending;
    integer mi;

    assign mem_data_rd = rd_data_reg;

    initial begin
        rd_pending = 0;
        rd_data_reg = 8'd0;
        for (mi = 0; mi < 16; mi = mi + 1) begin
            good_mem[mi] = 8'hXX;
        end
    end

    // Memory model: react AFTER DUT with #1 delay to avoid race conditions
    always @(posedge clk) begin
        #1;
        // Write
        if (mem_we) begin
            good_mem[mem_addr] = mem_data_wr;
        end
        // Read: latch address on re, deliver data next cycle
        if (rd_pending) begin
            rd_data_reg = good_mem[rd_addr_latched];
        end
        rd_pending = 0;
        if (mem_re) begin
            rd_addr_latched = mem_addr;
            rd_pending = 1;
        end
    end

    integer wait_cnt;

    initial begin
        $display("Testing Memory BIST...");

        rst = 1; start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(busy === 1'b0, "Reset: busy=0");
        check(done === 1'b0, "Reset: done=0");
        check(pass_out === 1'b0, "Reset: pass=0");
        check(fail_out === 1'b0, "Reset: fail=0");

        rst = 0;
        @(posedge clk); #1;

        // ---- Test 1: BIST on good memory -> should pass ----
        for (mi = 0; mi < 16; mi = mi + 1) begin
            good_mem[mi] = 8'hAA;
        end

        start = 1;
        @(posedge clk); #1;
        start = 0;

        check(busy === 1'b1, "Good mem: busy=1 after start");

        // Wait for BIST to complete
        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 2000) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(done === 1'b1, "Good mem: done asserted");
        check(pass_out === 1'b1, "Good mem: pass=1");
        check(fail_out === 1'b0, "Good mem: fail=0");
        check(busy === 1'b0, "Good mem: busy cleared");

        @(posedge clk); #1;
        check(done === 1'b0, "Good mem: done single cycle");

        // pass should be held
        check(pass_out === 1'b1, "Good mem: pass held after done");

        @(posedge clk); #1;

        // ---- Test 2: Start ignored when busy ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        start = 1;
        @(posedge clk); #1;
        start = 0;

        // Try another start while busy
        @(posedge clk); #1;
        @(posedge clk); #1;
        start = 1;
        @(posedge clk); #1;
        start = 0;

        check(busy === 1'b1, "Busy ignore: still busy");

        // Wait for completion
        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 2000) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(done === 1'b1, "Busy ignore: done");
        check(pass_out === 1'b1, "Busy ignore: still passes");

        @(posedge clk); #1;

        // ---- Test 3: Reset during BIST ----
        start = 1;
        @(posedge clk); #1;
        start = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        rst = 1;
        @(posedge clk); #1;
        check(busy === 1'b0, "Reset during BIST: busy=0");
        check(done === 1'b0, "Reset during BIST: done=0");
        check(pass_out === 1'b0, "Reset during BIST: pass=0");
        check(fail_out === 1'b0, "Reset during BIST: fail=0");
        rst = 0;
        @(posedge clk); #1;

        // ---- Test 4: Re-run after reset passes ----
        start = 1;
        @(posedge clk); #1;
        start = 0;

        wait_cnt = 0;
        while (done !== 1'b1 && wait_cnt < 2000) begin
            @(posedge clk); #1;
            wait_cnt = wait_cnt + 1;
        end

        check(done === 1'b1, "Re-run after reset: done");
        check(pass_out === 1'b1, "Re-run after reset: pass");

        @(posedge clk); #1;

        // ---- Test 5: Verify mem_we and mem_re are properly asserted ----
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        begin : count_ops
            integer we_count, re_count;
            we_count = 0;
            re_count = 0;

            start = 1;
            @(posedge clk); #1;
            start = 0;

            while (done !== 1'b1 && we_count + re_count < 5000) begin
                if (mem_we) we_count = we_count + 1;
                if (mem_re) re_count = re_count + 1;
                @(posedge clk); #1;
            end

            // Total writes: M0(16) + M1(16) + M2(16) + M3(16) + M4(16) = 80
            // Total reads: M1(16) + M2(16) + M3(16) + M4(16) + M5(16) = 80
            check(we_count >= 70 && we_count <= 90, "Op counts: we_count reasonable");
            check(re_count >= 70 && re_count <= 90, "Op counts: re_count reasonable");
        end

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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
