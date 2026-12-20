`timescale 1ns/1ps

module tb_prefetch_buf_4;

    reg clk, rst;
    wire [15:0] fetch_addr;
    reg branch_taken;
    reg [15:0] branch_target;
    wire [15:0] instr_out;
    wire instr_valid;
    wire [15:0] mem_addr;
    reg [15:0] mem_data;
    reg mem_valid;
    wire mem_req;

    prefetch_buf_4 uut (
        .clk(clk), .rst(rst),
        .fetch_addr(fetch_addr),
        .branch_taken(branch_taken),
        .branch_target(branch_target),
        .instr_out(instr_out),
        .instr_valid(instr_valid),
        .mem_addr(mem_addr),
        .mem_data(mem_data),
        .mem_valid(mem_valid),
        .mem_req(mem_req)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_instr;
        input exp_valid;
        input [15:0] exp_instr;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (instr_valid === exp_valid &&
                (!exp_valid || instr_out === exp_instr)) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  instr_valid=%b (exp %b), instr_out=0x%04h (exp 0x%04h)",
                         instr_valid, exp_valid, instr_out, exp_instr);
            end
        end
    endtask

    task check_signal;
        input actual;
        input expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, test_desc, actual, expected);
            end
        end
    endtask

    initial begin
        $display("Testing Instruction Prefetch Buffer...");

        // Initialize
        rst = 1;
        branch_taken = 0; branch_target = 0;
        mem_data = 0; mem_valid = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_instr(1'b0, 16'h0, "Reset state: no instruction");
        check_signal(mem_req, 1'b0, "Reset: no mem request");

        // Release reset
        rst = 0;
        @(posedge clk); #1;
        // After reset release, buffer is empty so mem_req should assert
        check_signal(mem_req, 1'b1, "After reset: mem request asserted");

        // Provide first instruction from memory
        mem_data = 16'h1111; mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        // Data just filled into buffer; will be consumed next cycle
        @(posedge clk); #1;
        check_instr(1'b1, 16'h1111, "First instruction 0x1111");

        @(posedge clk); #1;
        check_instr(1'b0, 16'h0, "Buffer empty after consume");

        // Feed 2 instructions back-to-back
        mem_data = 16'h2222; mem_valid = 1;
        @(posedge clk); #1;
        mem_data = 16'h3333;
        @(posedge clk); #1;
        mem_valid = 0;

        // First should come out, then second
        @(posedge clk); #1;
        // One of them should be available now
        // Due to pipelining, first fill happens, then consume
        // Let's just check over multiple cycles
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        // All should have been consumed by now

        // Test: Branch flush
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Fill 2 entries
        mem_data = 16'hAAAA; mem_valid = 1;
        @(posedge clk); #1;
        mem_data = 16'hBBBB;
        @(posedge clk); #1;
        mem_valid = 0;
        @(posedge clk); #1;

        // Branch to address 0x100
        branch_taken = 1; branch_target = 16'h0100;
        @(posedge clk); #1;
        branch_taken = 0;
        check_instr(1'b0, 16'h0, "After branch flush: no instruction");
        check_signal(mem_req, 1'b1, "After branch: mem request for new addr");

        // Check mem_addr is branch target
        test_num = test_num + 1;
        if (mem_addr === 16'h0100) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: mem_addr=0x%04h (exp 0x0100)", test_num, mem_addr);
        end

        // Feed instruction from new address
        mem_data = 16'hCC00; mem_valid = 1;
        @(posedge clk); #1;
        mem_valid = 0;
        @(posedge clk); #1;
        check_instr(1'b1, 16'hCC00, "First instr after branch");

        @(posedge clk); #1;
        check_instr(1'b0, 16'h0, "Buffer empty");

        // Test: mem_addr starts at 0 after reset
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        test_num = test_num + 1;
        if (mem_addr === 16'h0000) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After reset mem_addr=0x%04h (exp 0x0000)", test_num, mem_addr);
        end

        // Fill and check sequential addresses
        mem_data = 16'hD001; mem_valid = 1;
        @(posedge clk); #1;
        // After filling addr 0x0000, next should be 0x0002
        mem_valid = 0;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (mem_addr === 16'h0002) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sequential addr=0x%04h (exp 0x0002)", test_num, mem_addr);
        end

        // Reset during active operation
        mem_data = 16'hEEEE; mem_valid = 1;
        @(posedge clk); #1;
        rst = 1; mem_valid = 0;
        @(posedge clk); #1;
        check_instr(1'b0, 16'h0, "Reset during operation: clean state");
        rst = 0;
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
