`timescale 1ns/1ps

module tb_crossbar_arb_4x4;

    reg clk;
    reg rst;
    reg [3:0] req0, req1, req2, req3;
    reg [7:0] data_in0, data_in1, data_in2, data_in3;
    wire [3:0] grant0, grant1, grant2, grant3;
    wire [7:0] data_out0, data_out1, data_out2, data_out3;
    wire [3:0] data_valid;

    crossbar_arb_4x4 uut (
        .clk(clk),
        .rst(rst),
        .req0(req0), .req1(req1), .req2(req2), .req3(req3),
        .data_in0(data_in0), .data_in1(data_in1), .data_in2(data_in2), .data_in3(data_in3),
        .grant0(grant0), .grant1(grant1), .grant2(grant2), .grant3(grant3),
        .data_out0(data_out0), .data_out1(data_out1), .data_out2(data_out2), .data_out3(data_out3),
        .data_valid(data_valid)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_grant;
        input [3:0] exp_g0;
        input [3:0] exp_g1;
        input [3:0] exp_g2;
        input [3:0] exp_g3;
        input [3:0] exp_dv;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (grant0 === exp_g0 && grant1 === exp_g1 &&
                grant2 === exp_g2 && grant3 === exp_g3 &&
                data_valid === exp_dv) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  grant0=%b (exp %b), grant1=%b (exp %b)", grant0, exp_g0, grant1, exp_g1);
                $display("  grant2=%b (exp %b), grant3=%b (exp %b)", grant2, exp_g2, grant3, exp_g3);
                $display("  data_valid=%b (exp %b)", data_valid, exp_dv);
            end
        end
    endtask

    task check_data;
        input [7:0] exp_d0;
        input [7:0] exp_d1;
        input [7:0] exp_d2;
        input [7:0] exp_d3;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out0 === exp_d0 && data_out1 === exp_d1 &&
                data_out2 === exp_d2 && data_out3 === exp_d3) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  data_out0=%h (exp %h), data_out1=%h (exp %h)",
                         data_out0, exp_d0, data_out1, exp_d1);
                $display("  data_out2=%h (exp %h), data_out3=%h (exp %h)",
                         data_out2, exp_d2, data_out3, exp_d3);
            end
        end
    endtask

    initial begin
        $display("Testing 4x4 Crossbar Switch...");

        rst = 1;
        req0 = 4'd0; req1 = 4'd0; req2 = 4'd0; req3 = 4'd0;
        data_in0 = 8'hAA; data_in1 = 8'hBB; data_in2 = 8'hCC; data_in3 = 8'hDD;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // After reset: all grants 0, data_valid 0
        check_grant(4'b0000, 4'b0000, 4'b0000, 4'b0000, 4'b0000, "Reset: no grants");
        check_data(8'h00, 8'h00, 8'h00, 8'h00, "Reset: data=0");

        rst = 0;

        // Test 1: Single request - input 0 requests output 0
        req0 = 4'b0001; // input 0 wants output 0
        @(posedge clk); #1;
        // grant0 should grant input 0 (grant0[0]=1)
        check_grant(4'b0001, 4'b0000, 4'b0000, 4'b0000, 4'b0001, "Input 0->Output 0");
        check_data(8'hAA, 8'h00, 8'h00, 8'h00, "Data: out0=AA");

        req0 = 4'd0;
        @(posedge clk); #1;
        check_grant(4'b0000, 4'b0000, 4'b0000, 4'b0000, 4'b0000, "No requests: no grants");

        // Test 2: Multiple inputs to different outputs (no contention)
        req0 = 4'b0001; // in0 -> out0
        req1 = 4'b0010; // in1 -> out1
        req2 = 4'b0100; // in2 -> out2
        req3 = 4'b1000; // in3 -> out3
        @(posedge clk); #1;
        check_grant(4'b0001, 4'b0010, 4'b0100, 4'b1000, 4'b1111, "4 different paths, no contention");
        check_data(8'hAA, 8'hBB, 8'hCC, 8'hDD, "Data routed correctly");

        req0 = 4'd0; req1 = 4'd0; req2 = 4'd0; req3 = 4'd0;
        @(posedge clk); #1;

        // Test 3: Contention - inputs 0 and 1 both request output 0
        // Priority is at 0 (after reset + grant to 0, prio should be 1)
        // After test 1, prio[0] was updated to 1. After test 2, prio[0] granted input 0, so prio[0]=1.
        // Now with inputs 0,1 requesting: scan from prio=1, input 1 is first found
        req0 = 4'b0001; // in0 -> out0
        req1 = 4'b0001; // in1 -> out0
        @(posedge clk); #1;
        check_grant(4'b0010, 4'b0000, 4'b0000, 4'b0000, 4'b0001, "Contention: prio=1, grants input 1");
        check_data(8'hBB, 8'h00, 8'h00, 8'h00, "Data: out0=BB (from input 1)");

        // Next cycle: prio[0] should advance to 2. In0 and in1 still requesting.
        // Scan from 2: input 2 not requesting, 3 not requesting, 0 requesting -> grants input 0
        @(posedge clk); #1;
        check_grant(4'b0001, 4'b0000, 4'b0000, 4'b0000, 4'b0001, "Round-robin: now grants input 0");
        check_data(8'hAA, 8'h00, 8'h00, 8'h00, "Data: out0=AA (from input 0)");

        req0 = 4'd0; req1 = 4'd0;
        @(posedge clk); #1;

        // Test 4: All inputs request same output (output 2)
        req0 = 4'b0100; req1 = 4'b0100; req2 = 4'b0100; req3 = 4'b0100;
        // prio[2] should be at some value. After test 2, prio[2] was set to 3 (granted input 2, +1=3).
        // No other grants to output 2 since then. So prio[2]=3.
        // Scan from 3: input 3 requesting -> grant input 3
        @(posedge clk); #1;
        check_grant(4'b0000, 4'b0000, 4'b1000, 4'b0000, 4'b0100, "All->out2: prio=3, grant in3");

        // prio[2] -> 0. Scan from 0: input 0 requesting -> grant input 0
        @(posedge clk); #1;
        check_grant(4'b0000, 4'b0000, 4'b0001, 4'b0000, 4'b0100, "All->out2: prio=0, grant in0");

        // prio[2] -> 1. Scan from 1: input 1
        @(posedge clk); #1;
        check_grant(4'b0000, 4'b0000, 4'b0010, 4'b0000, 4'b0100, "All->out2: prio=1, grant in1");

        // prio[2] -> 2. Scan from 2: input 2
        @(posedge clk); #1;
        check_grant(4'b0000, 4'b0000, 4'b0100, 4'b0000, 4'b0100, "All->out2: prio=2, grant in2");

        req0 = 4'd0; req1 = 4'd0; req2 = 4'd0; req3 = 4'd0;
        @(posedge clk); #1;

        // Test 5: Input requesting multiple outputs - gets granted by each output independently
        req0 = 4'b1111; // in0 requests all outputs
        @(posedge clk); #1;
        // All output arbiters should grant input 0 (only requestor)
        check_grant(4'b0001, 4'b0001, 4'b0001, 4'b0001, 4'b1111, "In0 requests all: granted everywhere");
        check_data(8'hAA, 8'hAA, 8'hAA, 8'hAA, "All outputs get AA");

        req0 = 4'd0;
        @(posedge clk); #1;

        // Test 6: Verify data changes with different input data
        data_in0 = 8'h11; data_in1 = 8'h22; data_in2 = 8'h33; data_in3 = 8'h44;
        req0 = 4'b1000; // in0 -> out3
        req3 = 4'b0001; // in3 -> out0
        @(posedge clk); #1;
        check_data(8'h44, 8'h00, 8'h00, 8'h11, "Cross-connect: out0=in3(44), out3=in0(11)");

        req0 = 4'd0; req3 = 4'd0;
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
