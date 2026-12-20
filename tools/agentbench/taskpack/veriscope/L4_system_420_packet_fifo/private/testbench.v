`timescale 1ns/1ps

module tb_packet_fifo;

    reg clk, rst;
    reg wr_en, commit, rollback, rd_en;
    reg [7:0] wr_data;
    wire [7:0] rd_data;
    wire empty, full, pkt_available;

    packet_fifo_16x8 uut (
        .clk(clk), .rst(rst),
        .wr_en(wr_en), .wr_data(wr_data),
        .commit(commit), .rollback(rollback),
        .rd_en(rd_en), .rd_data(rd_data),
        .empty(empty), .full(full), .pkt_available(pkt_available)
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

    integer idx;

    initial begin
        $display("Testing Packet FIFO with Commit/Rollback...");

        rst = 1; wr_en = 0; commit = 0; rollback = 0; rd_en = 0; wr_data = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check(empty === 1'b1, "Reset: empty=1");
        check(full === 1'b0, "Reset: full=0");
        check(pkt_available === 1'b0, "Reset: pkt_available=0");

        rst = 0;
        @(posedge clk); #1;

        // ---- Test: Write without commit, data not readable ----
        wr_en = 1; wr_data = 8'hAA;
        @(posedge clk); #1;
        wr_en = 0;
        check(empty === 1'b1, "Uncommitted write: empty=1");
        check(pkt_available === 1'b0, "Uncommitted write: pkt_available=0");

        // ---- Test: Commit makes data available ----
        commit = 1;
        @(posedge clk); #1;
        commit = 0;
        check(empty === 1'b0, "After commit: empty=0");
        check(pkt_available === 1'b1, "After commit: pkt_available=1");

        // ---- Test: Read committed data ----
        rd_en = 1;
        @(posedge clk); #1;
        rd_en = 0;
        check(rd_data === 8'hAA, "Read: got 0xAA");
        check(empty === 1'b1, "After read: empty=1");

        // ---- Test: Write multiple then commit ----
        for (idx = 0; idx < 4; idx = idx + 1) begin
            wr_en = 1; wr_data = idx[7:0] + 8'h10;
            @(posedge clk); #1;
        end
        wr_en = 0;
        check(pkt_available === 1'b0, "4 writes uncommitted: pkt_available=0");

        commit = 1;
        @(posedge clk); #1;
        commit = 0;
        check(pkt_available === 1'b1, "After commit 4: pkt_available=1");

        // Read all 4
        for (idx = 0; idx < 4; idx = idx + 1) begin
            rd_en = 1;
            @(posedge clk); #1;
            check(rd_data === (idx[7:0] + 8'h10), "Read multi-commit data");
        end
        rd_en = 0;
        check(empty === 1'b1, "All 4 read: empty=1");

        // ---- Test: Rollback discards uncommitted ----
        wr_en = 1; wr_data = 8'hFF;
        @(posedge clk); #1;
        wr_data = 8'hFE;
        @(posedge clk); #1;
        wr_data = 8'hFD;
        @(posedge clk); #1;
        wr_en = 0;

        rollback = 1;
        @(posedge clk); #1;
        rollback = 0;
        check(empty === 1'b1, "After rollback: empty=1");
        check(pkt_available === 1'b0, "After rollback: pkt_available=0");

        // Write again after rollback, commit, and read
        wr_en = 1; wr_data = 8'hBB;
        @(posedge clk); #1;
        wr_en = 0;
        commit = 1;
        @(posedge clk); #1;
        commit = 0;

        rd_en = 1;
        @(posedge clk); #1;
        rd_en = 0;
        check(rd_data === 8'hBB, "After rollback+rewrite: got 0xBB");

        // ---- Test: Simultaneous commit and write ----
        wr_en = 1; wr_data = 8'hC0; commit = 1;
        @(posedge clk); #1;
        wr_en = 0; commit = 0;
        // The write in the same cycle as commit should be included
        check(pkt_available === 1'b1, "Sim commit+write: pkt_available=1");

        rd_en = 1;
        @(posedge clk); #1;
        rd_en = 0;
        check(rd_data === 8'hC0, "Sim commit+write: read 0xC0");

        // ---- Test: Simultaneous rollback and commit (rollback wins) ----
        wr_en = 1; wr_data = 8'hDD;
        @(posedge clk); #1;
        wr_en = 0;

        commit = 1; rollback = 1;
        @(posedge clk); #1;
        commit = 0; rollback = 0;
        check(pkt_available === 1'b0, "Sim rollback+commit: rollback wins, pkt_available=0");

        // ---- Test: Fill FIFO to full ----
        for (idx = 0; idx < 16; idx = idx + 1) begin
            wr_en = 1; wr_data = idx[7:0];
            @(posedge clk); #1;
        end
        wr_en = 0;
        check(full === 1'b1, "16 writes: full=1");

        // Write when full should be ignored
        wr_en = 1; wr_data = 8'hEE;
        @(posedge clk); #1;
        wr_en = 0;

        // Commit all
        commit = 1;
        @(posedge clk); #1;
        commit = 0;

        // Read all 16
        for (idx = 0; idx < 16; idx = idx + 1) begin
            rd_en = 1;
            @(posedge clk); #1;
            check(rd_data === idx[7:0], "Full FIFO read back");
        end
        rd_en = 0;
        check(empty === 1'b1, "After reading all 16: empty=1");
        check(full === 1'b0, "After reading all 16: full=0");

        // ---- Test: Reset during operation ----
        wr_en = 1; wr_data = 8'h55;
        @(posedge clk); #1;
        wr_en = 0;
        commit = 1;
        @(posedge clk); #1;
        commit = 0;

        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        check(empty === 1'b1, "Reset during op: empty=1");
        check(pkt_available === 1'b0, "Reset during op: pkt_available=0");
        check(full === 1'b0, "Reset during op: full=0");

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
