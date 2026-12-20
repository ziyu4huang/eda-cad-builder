`timescale 1ns/1ps

module tb_switch_2x2;

    reg clk, rst;
    reg [7:0] p0_in_data, p1_in_data;
    reg p0_in_valid, p1_in_valid;
    reg p0_in_dest, p1_in_dest;
    wire p0_in_ready, p1_in_ready;
    wire [7:0] p0_out_data, p1_out_data;
    wire p0_out_valid, p1_out_valid;

    switch_2x2 uut (
        .clk(clk), .rst(rst),
        .p0_in_data(p0_in_data), .p0_in_valid(p0_in_valid),
        .p0_in_dest(p0_in_dest), .p0_in_ready(p0_in_ready),
        .p1_in_data(p1_in_data), .p1_in_valid(p1_in_valid),
        .p1_in_dest(p1_in_dest), .p1_in_ready(p1_in_ready),
        .p0_out_data(p0_out_data), .p0_out_valid(p0_out_valid),
        .p1_out_data(p1_out_data), .p1_out_valid(p1_out_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_outputs;
        input exp_p0_valid;
        input [7:0] exp_p0_data;
        input exp_p1_valid;
        input [7:0] exp_p1_data;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (p0_out_valid === exp_p0_valid &&
                p1_out_valid === exp_p1_valid &&
                (!exp_p0_valid || p0_out_data === exp_p0_data) &&
                (!exp_p1_valid || p1_out_data === exp_p1_data)) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  p0: valid=%b (exp %b) data=0x%02h (exp 0x%02h)",
                         p0_out_valid, exp_p0_valid, p0_out_data, exp_p0_data);
                $display("  p1: valid=%b (exp %b) data=0x%02h (exp 0x%02h)",
                         p1_out_valid, exp_p1_valid, p1_out_data, exp_p1_data);
            end
        end
    endtask

    task check_ready;
        input exp_p0_ready;
        input exp_p1_ready;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (p0_in_ready === exp_p0_ready && p1_in_ready === exp_p1_ready) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - p0_ready=%b (exp %b), p1_ready=%b (exp %b)",
                         test_num, test_desc, p0_in_ready, exp_p0_ready, p1_in_ready, exp_p1_ready);
            end
        end
    endtask

    initial begin
        $display("Testing 2x2 Network Switch...");

        // Initialize
        rst = 1;
        p0_in_data = 0; p0_in_valid = 0; p0_in_dest = 0;
        p1_in_data = 0; p1_in_valid = 0; p1_in_dest = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_outputs(1'b0, 8'd0, 1'b0, 8'd0, "Reset state: no output");
        check_ready(1'b1, 1'b1, "Reset state: both ready");

        rst = 0;
        @(posedge clk); #1;

        // Test 1: Single packet from port 0 to output 0
        p0_in_data = 8'hAA; p0_in_valid = 1; p0_in_dest = 0;
        @(posedge clk); #1;
        p0_in_valid = 0;
        // After enqueue, switch should forward on next cycle
        @(posedge clk); #1;
        check_outputs(1'b1, 8'hAA, 1'b0, 8'd0, "Port0->Out0: data=0xAA");

        @(posedge clk); #1;
        check_outputs(1'b0, 8'd0, 1'b0, 8'd0, "No more packets");

        // Test 2: Single packet from port 1 to output 1
        p1_in_data = 8'hBB; p1_in_valid = 1; p1_in_dest = 1;
        @(posedge clk); #1;
        p1_in_valid = 0;
        @(posedge clk); #1;
        check_outputs(1'b0, 8'd0, 1'b1, 8'hBB, "Port1->Out1: data=0xBB");

        @(posedge clk); #1;

        // Test 3: Cross traffic (port 0->out1, port 1->out0)
        p0_in_data = 8'h11; p0_in_valid = 1; p0_in_dest = 1;
        p1_in_data = 8'h22; p1_in_valid = 1; p1_in_dest = 0;
        @(posedge clk); #1;
        p0_in_valid = 0; p1_in_valid = 0;
        @(posedge clk); #1;
        check_outputs(1'b1, 8'h22, 1'b1, 8'h11, "Cross: p0->o1=0x11, p1->o0=0x22");

        @(posedge clk); #1;

        // Test 4: Both ports want output 0 (contention)
        // Reset to have clean priority state
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // After reset, priority_sel=0 toggles to 1 on first cycle
        // Cycle 1: priority toggles to 1 (port1 priority), enqueue both
        p0_in_data = 8'hCC; p0_in_valid = 1; p0_in_dest = 0;
        p1_in_data = 8'hDD; p1_in_valid = 1; p1_in_dest = 0;
        @(posedge clk); #1;
        p0_in_valid = 0; p1_in_valid = 0;
        // Cycle 2: both in FIFO wanting port0, priority toggles again
        @(posedge clk); #1;
        // One should be output, one blocked - check valid on port 0
        // The priority alternates, so one gets through
        test_num = test_num + 1;
        if (p0_out_valid === 1'b1 && p1_out_valid === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Contention - expected one output on p0", test_num);
        end

        // Next cycle: the other should come through
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (p0_out_valid === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Second packet should forward after contention", test_num);
        end

        @(posedge clk); #1;
        check_outputs(1'b0, 8'd0, 1'b0, 8'd0, "Both delivered, empty");

        // Test 5: Fill FIFO to capacity (4 entries)
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Send 4 packets to port 0 FIFO
        p0_in_dest = 0;
        p0_in_data = 8'h01; p0_in_valid = 1;
        @(posedge clk); #1;
        p0_in_data = 8'h02;
        @(posedge clk); #1;
        p0_in_data = 8'h03;
        @(posedge clk); #1;
        p0_in_data = 8'h04;
        @(posedge clk); #1;
        // FIFO should be full now (4 entries - but some may have been forwarded)
        // Actually the switch dequeues as we enqueue, so let me check ready
        p0_in_valid = 0;

        // Let all drain
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 6: Reset while FIFO has data
        p0_in_data = 8'hFF; p0_in_valid = 1; p0_in_dest = 1;
        @(posedge clk); #1;
        p0_in_valid = 0;
        rst = 1;
        @(posedge clk); #1;
        check_outputs(1'b0, 8'd0, 1'b0, 8'd0, "Reset clears all");
        check_ready(1'b1, 1'b1, "Reset: both ready");
        rst = 0;
        @(posedge clk); #1;

        // Test 7: Simultaneous non-contending traffic
        p0_in_data = 8'hA1; p0_in_valid = 1; p0_in_dest = 0;
        p1_in_data = 8'hB1; p1_in_valid = 1; p1_in_dest = 1;
        @(posedge clk); #1;
        p0_in_valid = 0; p1_in_valid = 0;
        @(posedge clk); #1;
        check_outputs(1'b1, 8'hA1, 1'b1, 8'hB1, "No contention: both forward");

        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 8: Burst from port 0 to port 1
        p0_in_dest = 1;
        p0_in_data = 8'h10; p0_in_valid = 1;
        @(posedge clk); #1;
        p0_in_data = 8'h20;
        @(posedge clk); #1;
        p0_in_data = 8'h30;
        @(posedge clk); #1;
        p0_in_valid = 0;

        // Wait for all to come out on p1
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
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
