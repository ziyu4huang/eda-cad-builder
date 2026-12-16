`timescale 1ns/1ps

module tb_arb_bus_3m2s;

    reg clk, rst;
    reg m0_req, m1_req, m2_req;
    reg [15:0] m0_addr, m1_addr, m2_addr;
    reg [7:0] m0_wdata, m1_wdata, m2_wdata;
    reg m0_we, m1_we, m2_we;
    wire [7:0] m0_rdata, m1_rdata, m2_rdata;
    wire m0_ack, m1_ack, m2_ack;

    arb_bus_3m2s uut (
        .clk(clk), .rst(rst),
        .m0_req(m0_req), .m0_addr(m0_addr), .m0_wdata(m0_wdata), .m0_we(m0_we),
        .m0_rdata(m0_rdata), .m0_ack(m0_ack),
        .m1_req(m1_req), .m1_addr(m1_addr), .m1_wdata(m1_wdata), .m1_we(m1_we),
        .m1_rdata(m1_rdata), .m1_ack(m1_ack),
        .m2_req(m2_req), .m2_addr(m2_addr), .m2_wdata(m2_wdata), .m2_we(m2_we),
        .m2_rdata(m2_rdata), .m2_ack(m2_ack)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_ack;
        input exp_m0_ack;
        input exp_m1_ack;
        input exp_m2_ack;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (m0_ack !== exp_m0_ack || m1_ack !== exp_m1_ack || m2_ack !== exp_m2_ack) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - ack=%b%b%b (exp %b%b%b)",
                         test_num, desc, m0_ack, m1_ack, m2_ack, exp_m0_ack, exp_m1_ack, exp_m2_ack);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task check_rdata;
        input [1:0] master;
        input [7:0] exp_data;
        input [255:0] desc;
        reg [7:0] actual;
        begin
            test_num = test_num + 1;
            case (master)
                2'd0: actual = m0_rdata;
                2'd1: actual = m1_rdata;
                2'd2: actual = m2_rdata;
                default: actual = 8'hXX;
            endcase
            if (actual !== exp_data) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - m%0d_rdata=%h (exp %h)",
                         test_num, desc, master, actual, exp_data);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Arbitrated Bus 3M2S...");

        rst = 1;
        m0_req = 0; m0_addr = 0; m0_wdata = 0; m0_we = 0;
        m1_req = 0; m1_addr = 0; m1_wdata = 0; m1_we = 0;
        m2_req = 0; m2_addr = 0; m2_wdata = 0; m2_we = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: No requests - no acks
        check_ack(1'b0, 1'b0, 1'b0, "No req: all ack=0");

        // Test 2: M0 writes to slave 0
        m0_req = 1; m0_addr = 16'h0010; m0_wdata = 8'hAA; m0_we = 1;
        @(posedge clk); #1;
        check_ack(1'b1, 1'b0, 1'b0, "M0 write to S0: m0_ack");
        m0_req = 0; m0_we = 0;
        @(posedge clk); #1;

        // Test 3: M0 reads back from slave 0
        m0_req = 1; m0_addr = 16'h0010; m0_we = 0;
        @(posedge clk); #1;
        check_ack(1'b1, 1'b0, 1'b0, "M0 read from S0: m0_ack");
        check_rdata(2'd0, 8'hAA, "M0 read S0[0x10]=AA");
        m0_req = 0;
        @(posedge clk); #1;

        // Test 4: M1 writes to slave 1
        m1_req = 1; m1_addr = 16'h0120; m1_wdata = 8'hBB; m1_we = 1;
        @(posedge clk); #1;
        check_ack(1'b0, 1'b1, 1'b0, "M1 write to S1: m1_ack");
        m1_req = 0; m1_we = 0;
        @(posedge clk); #1;

        // Test 5: M1 reads back
        m1_req = 1; m1_addr = 16'h0120; m1_we = 0;
        @(posedge clk); #1;
        check_ack(1'b0, 1'b1, 1'b0, "M1 read from S1: m1_ack");
        check_rdata(2'd1, 8'hBB, "M1 read S1[0x20]=BB");
        m1_req = 0;
        @(posedge clk); #1;

        // Test 6: M2 writes to slave 0
        m2_req = 1; m2_addr = 16'h0020; m2_wdata = 8'hCC; m2_we = 1;
        @(posedge clk); #1;
        check_ack(1'b0, 1'b0, 1'b1, "M2 write to S0: m2_ack");
        m2_req = 0; m2_we = 0;
        @(posedge clk); #1;

        // Test 7-9: Round-robin arbitration - all three request simultaneously
        // last_grant should be 2 after M2's transaction
        // So priority order: m0 first (from last_grant=2, next is 0)
        m0_req = 1; m0_addr = 16'h0010; m0_we = 0;
        m1_req = 1; m1_addr = 16'h0120; m1_we = 0;
        m2_req = 1; m2_addr = 16'h0020; m2_we = 0;
        @(posedge clk); #1;
        // last_grant was 2, so m0 should win
        check_ack(1'b1, 1'b0, 1'b0, "RR: m0 wins (last=2)");
        check_rdata(2'd0, 8'hAA, "RR: m0 reads S0[0x10]=AA");

        @(posedge clk); #1;
        // last_grant now 0, so m1 should win
        check_ack(1'b0, 1'b1, 1'b0, "RR: m1 wins (last=0)");
        check_rdata(2'd1, 8'hBB, "RR: m1 reads S1[0x20]=BB");

        @(posedge clk); #1;
        // last_grant now 1, so m2 should win
        check_ack(1'b0, 1'b0, 1'b1, "RR: m2 wins (last=1)");
        check_rdata(2'd2, 8'hCC, "RR: m2 reads S0[0x20]=CC");

        @(posedge clk); #1;
        // last_grant now 2, so m0 should win again
        check_ack(1'b1, 1'b0, 1'b0, "RR: m0 wins again (last=2)");

        m0_req = 0; m1_req = 0; m2_req = 0;
        @(posedge clk); #1;

        // Test: Only m1 and m2 contend
        // last_grant = 0 (from previous m0 grant)
        m1_req = 1; m1_addr = 16'h0120; m1_we = 0;
        m2_req = 1; m2_addr = 16'h0020; m2_we = 0;
        @(posedge clk); #1;
        // last=0, check 1 first -> m1 wins
        check_ack(1'b0, 1'b1, 1'b0, "M1+M2: m1 wins (last=0)");

        @(posedge clk); #1;
        // last=1, check 2 first -> m2 wins
        check_ack(1'b0, 1'b0, 1'b1, "M1+M2: m2 wins (last=1)");

        m1_req = 0; m2_req = 0;
        @(posedge clk); #1;

        // Test: Write and read different slaves
        // M0 writes to S1, M1 reads from S0
        m0_req = 1; m0_addr = 16'h0150; m0_wdata = 8'hDD; m0_we = 1;
        @(posedge clk); #1;
        check_ack(1'b1, 1'b0, 1'b0, "M0 write S1[0x50]=DD");
        m0_req = 0; m0_we = 0;

        m1_req = 1; m1_addr = 16'h0150; m1_we = 0;
        @(posedge clk); #1;
        check_ack(1'b0, 1'b1, 1'b0, "M1 read S1[0x50]");
        check_rdata(2'd1, 8'hDD, "M1 read S1[0x50]=DD");
        m1_req = 0;
        @(posedge clk); #1;

        // Test: Access to invalid address returns 0x00
        m2_req = 1; m2_addr = 16'hFFFF; m2_we = 0;
        @(posedge clk); #1;
        check_ack(1'b0, 1'b0, 1'b1, "M2 invalid addr: ack");
        check_rdata(2'd2, 8'h00, "M2 invalid addr: data=00");
        m2_req = 0;
        @(posedge clk); #1;

        // Test: Reset clears memory
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        m0_req = 1; m0_addr = 16'h0010; m0_we = 0;
        @(posedge clk); #1;
        check_ack(1'b1, 1'b0, 1'b0, "After reset: m0_ack");
        check_rdata(2'd0, 8'h00, "After reset: S0[0x10]=00");
        m0_req = 0;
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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
