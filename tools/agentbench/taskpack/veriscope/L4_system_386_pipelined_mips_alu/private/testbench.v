`timescale 1ns/1ps

module tb_pipelined_alu_5stage;

    reg clk;
    reg rst;
    reg [2:0] opcode;
    reg [15:0] rs, rt;
    reg [3:0] shamt;
    wire [15:0] result;
    wire result_valid;
    wire stall;

    pipelined_alu_5stage uut (
        .clk(clk),
        .rst(rst),
        .opcode(opcode),
        .rs(rs),
        .rt(rt),
        .shamt(shamt),
        .result(result),
        .result_valid(result_valid),
        .stall(stall)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_result;
        input [15:0] exp_result;
        input exp_valid;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (result === exp_result && result_valid === exp_valid) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - result=%0d (exp %0d), valid=%b (exp %b)",
                         test_num, test_desc, result, exp_result, result_valid, exp_valid);
            end
        end
    endtask

    task issue_op;
        input [2:0] op;
        input [15:0] a;
        input [15:0] b;
        input [3:0] sh;
        begin
            opcode = op; rs = a; rt = b; shamt = sh;
            @(posedge clk);
            #1;
        end
    endtask

    task send_nop;
        begin
            opcode = 3'b111; rs = 16'd0; rt = 16'd0; shamt = 4'd0;
            @(posedge clk);
            #1;
        end
    endtask

    task wait_cycles;
        input integer n;
        integer i;
        begin
            for (i = 0; i < n; i = i + 1) begin
                @(posedge clk);
                #1;
            end
        end
    endtask

    initial begin
        $display("Testing 5-Stage Pipelined ALU...");

        // Initialize
        rst = 1; opcode = 3'b111; rs = 0; rt = 0; shamt = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        check_result(16'd0, 1'b0, "Reset state");

        rst = 0;
        @(posedge clk); #1;

        // Test: ADD 100 + 200 = 300
        // Issue ADD, then NOPs to flush pipeline
        issue_op(3'b000, 16'd100, 16'd200, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        // After 5 stages from issue, result should be valid
        check_result(16'd300, 1'b1, "ADD 100+200=300");

        // Flush pipeline
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SUB 500 - 200 = 300
        issue_op(3'b001, 16'd500, 16'd200, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd300, 1'b1, "SUB 500-200=300");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: AND 16'hFF00 & 16'h0F0F = 16'h0F00
        issue_op(3'b010, 16'hFF00, 16'h0F0F, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'h0F00, 1'b1, "AND FF00&0F0F=0F00");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: OR 16'hF000 | 16'h000F = 16'hF00F
        issue_op(3'b011, 16'hF000, 16'h000F, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'hF00F, 1'b1, "OR F000|000F=F00F");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SLT 10 < 20 = 1
        issue_op(3'b100, 16'd10, 16'd20, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd1, 1'b1, "SLT 10<20=1");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SLT 30 < 20 = 0
        issue_op(3'b100, 16'd30, 16'd20, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd0, 1'b1, "SLT 30<20=0");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SLL 16'd1 << 4 = 16'd16
        issue_op(3'b101, 16'd1, 16'd0, 4'd4);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd16, 1'b1, "SLL 1<<4=16");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SRL 16'd256 >> 4 = 16'd16
        issue_op(3'b110, 16'd256, 16'd0, 4'd4);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd16, 1'b1, "SRL 256>>4=16");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: NOP produces result=0, valid=1
        issue_op(3'b111, 16'd999, 16'd888, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd0, 1'b1, "NOP result=0 valid=1");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: ADD with large numbers 65535 + 1 = 0 (overflow wrap)
        issue_op(3'b000, 16'hFFFF, 16'd1, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'd0, 1'b1, "ADD overflow FFFF+1=0");

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: Reset mid-pipeline
        issue_op(3'b000, 16'd42, 16'd58, 4'd0);
        send_nop;
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_result(16'd0, 1'b0, "Reset clears pipeline");
        rst = 0;
        @(posedge clk); #1;

        // Flush
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        send_nop;

        // Test: SUB underflow 0 - 1 = 65535
        issue_op(3'b001, 16'd0, 16'd1, 4'd0);
        send_nop;
        send_nop;
        send_nop;
        send_nop;
        check_result(16'hFFFF, 1'b1, "SUB underflow 0-1=FFFF");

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
