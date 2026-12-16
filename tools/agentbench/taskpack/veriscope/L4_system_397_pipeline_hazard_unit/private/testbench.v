`timescale 1ns/1ps

module tb_hazard_unit;

    reg clk;
    reg rst;
    reg [2:0] id_rs1, id_rs2;
    reg [2:0] ex_rd, mem_rd, wb_rd;
    reg ex_reg_write, mem_reg_write, wb_reg_write;
    reg ex_mem_read;
    wire [1:0] fwd_a, fwd_b;
    wire stall, flush;

    hazard_unit uut (
        .clk(clk),
        .rst(rst),
        .id_rs1(id_rs1),
        .id_rs2(id_rs2),
        .ex_rd(ex_rd),
        .mem_rd(mem_rd),
        .wb_rd(wb_rd),
        .ex_reg_write(ex_reg_write),
        .mem_reg_write(mem_reg_write),
        .wb_reg_write(wb_reg_write),
        .ex_mem_read(ex_mem_read),
        .fwd_a(fwd_a),
        .fwd_b(fwd_b),
        .stall(stall),
        .flush(flush)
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

    task set_inputs;
        input [2:0] rs1, rs2, erd, mrd, wrd;
        input erw, mrw, wrw, emr;
        begin
            id_rs1 = rs1;
            id_rs2 = rs2;
            ex_rd = erd;
            mem_rd = mrd;
            wb_rd = wrd;
            ex_reg_write = erw;
            mem_reg_write = mrw;
            wb_reg_write = wrw;
            ex_mem_read = emr;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing Pipeline Hazard Unit...");

        // Initialize all inputs
        rst = 1;
        id_rs1 = 0; id_rs2 = 0;
        ex_rd = 0; mem_rd = 0; wb_rd = 0;
        ex_reg_write = 0; mem_reg_write = 0; wb_reg_write = 0;
        ex_mem_read = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "Reset: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "Reset: fwd_b=00");
        check({63'd0, stall}, {63'd0, 1'b0}, "Reset: stall=0");
        check({63'd0, flush}, {63'd0, 1'b0}, "Reset: flush=0");

        rst = 0;

        // === Test: No hazard (no reg_write) ===
        // id_rs1=1, id_rs2=2, ex_rd=1, but ex_reg_write=0
        set_inputs(3'd1, 3'd2, 3'd1, 3'd0, 3'd0, 1'b0, 1'b0, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "No hazard: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "No hazard: fwd_b=00");
        check({63'd0, stall}, {63'd0, 1'b0}, "No hazard: stall=0");

        // === Test: EX forwarding on operand A ===
        // id_rs1=3, ex_rd=3, ex_reg_write=1
        set_inputs(3'd3, 3'd0, 3'd3, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "EX fwd A: fwd_a=01");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "EX fwd A: fwd_b=00");
        check({63'd0, stall}, {63'd0, 1'b0}, "EX fwd A: stall=0");

        // === Test: EX forwarding on operand B ===
        set_inputs(3'd0, 3'd4, 3'd4, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "EX fwd B: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b01}, "EX fwd B: fwd_b=01");

        // === Test: EX forwarding on both A and B ===
        set_inputs(3'd5, 3'd5, 3'd5, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "EX fwd AB: fwd_a=01");
        check({62'd0, fwd_b}, {62'd0, 2'b01}, "EX fwd AB: fwd_b=01");

        // === Test: MEM forwarding on A (no EX hazard) ===
        set_inputs(3'd2, 3'd0, 3'd0, 3'd2, 3'd0, 1'b0, 1'b1, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b10}, "MEM fwd A: fwd_a=10");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "MEM fwd A: fwd_b=00");

        // === Test: MEM forwarding on B ===
        set_inputs(3'd0, 3'd6, 3'd0, 3'd6, 3'd0, 1'b0, 1'b1, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "MEM fwd B: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b10}, "MEM fwd B: fwd_b=10");

        // === Test: WB forwarding on A ===
        set_inputs(3'd7, 3'd0, 3'd0, 3'd0, 3'd7, 1'b0, 1'b0, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b11}, "WB fwd A: fwd_a=11");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "WB fwd A: fwd_b=00");

        // === Test: WB forwarding on B ===
        set_inputs(3'd0, 3'd1, 3'd0, 3'd0, 3'd1, 1'b0, 1'b0, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "WB fwd B: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b11}, "WB fwd B: fwd_b=11");

        // === Test: EX has priority over MEM ===
        // id_rs1=2, ex_rd=2 (write), mem_rd=2 (write)
        set_inputs(3'd2, 3'd0, 3'd2, 3'd2, 3'd0, 1'b1, 1'b1, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "EX>MEM: fwd_a=01");

        // === Test: MEM has priority over WB ===
        set_inputs(3'd3, 3'd0, 3'd0, 3'd3, 3'd3, 1'b0, 1'b1, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b10}, "MEM>WB: fwd_a=10");

        // === Test: EX has priority over WB ===
        set_inputs(3'd4, 3'd0, 3'd4, 3'd0, 3'd4, 1'b1, 1'b0, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "EX>WB: fwd_a=01");

        // === Test: All three stages have hazard, EX wins ===
        set_inputs(3'd5, 3'd5, 3'd5, 3'd5, 3'd5, 1'b1, 1'b1, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "All: fwd_a=01 (EX)");
        check({62'd0, fwd_b}, {62'd0, 2'b01}, "All: fwd_b=01 (EX)");

        // === Test: R0 is never forwarded ===
        set_inputs(3'd0, 3'd0, 3'd0, 3'd0, 3'd0, 1'b1, 1'b1, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "R0 no fwd: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "R0 no fwd: fwd_b=00");

        // === Test: Load-use hazard on rs1 ===
        // ex_mem_read=1, ex_rd=3, id_rs1=3
        set_inputs(3'd3, 3'd0, 3'd3, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b1);
        check({63'd0, stall}, {63'd0, 1'b1}, "Load-use rs1: stall=1");
        check({63'd0, flush}, {63'd0, 1'b1}, "Load-use rs1: flush=1");

        // === Test: Load-use hazard on rs2 ===
        set_inputs(3'd0, 3'd4, 3'd4, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b1);
        check({63'd0, stall}, {63'd0, 1'b1}, "Load-use rs2: stall=1");
        check({63'd0, flush}, {63'd0, 1'b1}, "Load-use rs2: flush=1");

        // === Test: Load-use hazard on both ===
        set_inputs(3'd2, 3'd2, 3'd2, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b1);
        check({63'd0, stall}, {63'd0, 1'b1}, "Load-use both: stall=1");
        check({63'd0, flush}, {63'd0, 1'b1}, "Load-use both: flush=1");

        // === Test: No load-use for R0 ===
        set_inputs(3'd0, 3'd0, 3'd0, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b1);
        check({63'd0, stall}, {63'd0, 1'b0}, "Load R0: no stall");
        check({63'd0, flush}, {63'd0, 1'b0}, "Load R0: no flush");

        // === Test: mem_read but no match => no stall ===
        set_inputs(3'd1, 3'd2, 3'd5, 3'd0, 3'd0, 1'b1, 1'b0, 1'b0, 1'b1);
        check({63'd0, stall}, {63'd0, 1'b0}, "Load no match: stall=0");
        check({63'd0, flush}, {63'd0, 1'b0}, "Load no match: flush=0");

        // === Test: Mixed - fwd_a from MEM, fwd_b from WB ===
        set_inputs(3'd1, 3'd2, 3'd0, 3'd1, 3'd2, 1'b0, 1'b1, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b10}, "Mixed: fwd_a=10 (MEM)");
        check({62'd0, fwd_b}, {62'd0, 2'b11}, "Mixed: fwd_b=11 (WB)");

        // === Test: fwd_a from EX, fwd_b from MEM ===
        set_inputs(3'd3, 3'd4, 3'd3, 3'd4, 3'd0, 1'b1, 1'b1, 1'b0, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b01}, "Mixed2: fwd_a=01 (EX)");
        check({62'd0, fwd_b}, {62'd0, 2'b10}, "Mixed2: fwd_b=10 (MEM)");

        // === Test: Different registers, no hazard ===
        set_inputs(3'd1, 3'd2, 3'd3, 3'd4, 3'd5, 1'b1, 1'b1, 1'b1, 1'b0);
        check({62'd0, fwd_a}, {62'd0, 2'b00}, "No match: fwd_a=00");
        check({62'd0, fwd_b}, {62'd0, 2'b00}, "No match: fwd_b=00");
        check({63'd0, stall}, {63'd0, 1'b0}, "No match: stall=0");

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
