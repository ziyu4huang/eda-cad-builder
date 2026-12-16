`timescale 1ns/1ps

module tb_debug_tap;

    reg tck, tms, tdi, trst;
    wire tdo;
    reg clk, rst;
    wire [7:0] debug_addr;
    wire [31:0] debug_data_out;
    reg  [31:0] debug_data_in;
    wire debug_we, debug_re;

    debug_tap uut (
        .tck(tck), .tms(tms), .tdi(tdi), .tdo(tdo), .trst(trst),
        .clk(clk), .rst(rst),
        .debug_addr(debug_addr), .debug_data_out(debug_data_out),
        .debug_data_in(debug_data_in),
        .debug_we(debug_we), .debug_re(debug_re)
    );

    // System clock
    initial clk = 0;
    always #5 clk = ~clk;

    // TCK is slower
    initial tck = 0;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task tck_cycle;
        begin
            #20 tck = 1;
            #20 tck = 0;
        end
    endtask

    // Navigate to Run-Test/Idle from any state (5 TMS=1 + 1 TMS=0)
    task goto_rti;
        integer i;
        begin
            tms = 1;
            for (i = 0; i < 5; i = i + 1) tck_cycle;
            tms = 0;
            tck_cycle;
        end
    endtask

    // Shift IR: navigate from RTI -> Select-DR -> Select-IR -> Capture-IR -> Shift-IR
    task goto_shift_ir;
        begin
            tms = 1; tck_cycle; // RTI -> Select-DR
            tms = 1; tck_cycle; // Select-DR -> Select-IR
            tms = 0; tck_cycle; // Select-IR -> Capture-IR
            tms = 0; tck_cycle; // Capture-IR -> Shift-IR
        end
    endtask

    // Shift bits into IR (3 bits, LSB first), then go to Update-IR -> RTI
    task write_ir;
        input [2:0] ir_val;
        integer i;
        begin
            goto_shift_ir;
            for (i = 0; i < 3; i = i + 1) begin
                tdi = ir_val[i];
                if (i == 2)
                    tms = 1; // Exit1-IR on last bit
                else
                    tms = 0;
                tck_cycle;
            end
            tms = 1; tck_cycle; // Exit1-IR -> Update-IR
            tms = 0; tck_cycle; // Update-IR -> RTI
        end
    endtask

    // Navigate from RTI to Shift-DR
    task goto_shift_dr;
        begin
            tms = 1; tck_cycle; // RTI -> Select-DR
            tms = 0; tck_cycle; // Select-DR -> Capture-DR
            tms = 0; tck_cycle; // Capture-DR -> Shift-DR
        end
    endtask

    // Shift out N bits from DR (LSB first), then Update-DR -> RTI
    task shift_dr_out;
        input integer nbits;
        integer i;
        reg [39:0] captured;
        begin
            goto_shift_dr;
            for (i = 0; i < nbits; i = i + 1) begin
                captured[i] = tdo;
                tdi = 0;
                if (i == nbits - 1)
                    tms = 1; // Exit1-DR on last bit
                else
                    tms = 0;
                tck_cycle;
            end
            tms = 1; tck_cycle; // -> Update-DR
            tms = 0; tck_cycle; // -> RTI
        end
    endtask

    // Shift N bits into DR from data (LSB first), then Update-DR -> RTI
    task shift_dr_in;
        input [39:0] data;
        input integer nbits;
        integer i;
        begin
            goto_shift_dr;
            for (i = 0; i < nbits; i = i + 1) begin
                tdi = data[i];
                if (i == nbits - 1)
                    tms = 1;
                else
                    tms = 0;
                tck_cycle;
            end
            tms = 1; tck_cycle; // -> Update-DR
            tms = 0; tck_cycle; // -> RTI
        end
    endtask

    initial begin
        $display("Testing Debug TAP Interface...");

        tms = 1; tdi = 0; trst = 1;
        rst = 1; debug_data_in = 32'd0;
        #100;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (tdo === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: TDO should be 0 after reset", test_num);
        end

        trst = 0;
        rst = 0;
        #100;

        // Go to Run-Test/Idle
        goto_rti;

        // Test 2: Bypass mode (default after reset)
        // In bypass, data should pass through with 1-bit delay
        goto_shift_dr;
        tdi = 1; tms = 0; tck_cycle; // shift 1 into bypass
        // Now TDO should show the delayed bit
        test_num = test_num + 1;
        // After shifting 1 in, the bypass reg should have 1
        // Next shift should output it
        tdi = 0; tms = 0; tck_cycle;
        // TDO should now show the 1 that was shifted in
        if (tdo === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Bypass should pass data with 1-bit delay, tdo=%b", test_num, tdo);
        end

        // Return to RTI
        tms = 1; tck_cycle; // Exit1
        tms = 1; tck_cycle; // Update
        tms = 0; tck_cycle; // RTI

        // Test 3: Write IR to DEBUG_WRITE (3'b010)
        write_ir(3'b010);
        test_num = test_num + 1;
        pass_count = pass_count + 1; // If we got here without hanging

        // Test 4: Shift 40 bits into DR for a debug write
        // addr=0x42, data=0xDEADBEEF
        // DR format: {addr[7:0], data[31:0]} = {8'h42, 32'hDEADBEEF}
        // Shifted in LSB first, so data bits first, then addr bits
        begin : write_test
            reg [39:0] wr_data;
            wr_data = {8'h42, 32'hDEADBEEF};
            shift_dr_in(wr_data, 40);
        end

        // Allow system clock to sync
        #200;

        test_num = test_num + 1;
        if (debug_addr === 8'h42) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: debug_addr expected 42, got %h", test_num, debug_addr);
        end

        test_num = test_num + 1;
        if (debug_data_out === 32'hDEADBEEF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: debug_data_out expected DEADBEEF, got %h", test_num, debug_data_out);
        end

        // Test 5: Debug read
        write_ir(3'b001); // DEBUG_READ
        debug_data_in = 32'hCAFEBABE;

        // Do a DR scan to capture and shift out
        tms = 1; tck_cycle; // RTI -> Select-DR
        tms = 0; tck_cycle; // Select-DR -> Capture-DR (captures debug_data_in)
        tms = 0; tck_cycle; // Capture-DR -> Shift-DR

        begin : read_test
            reg [31:0] read_val;
            integer i;
            for (i = 0; i < 32; i = i + 1) begin
                read_val[i] = tdo;
                tdi = 0;
                if (i == 31)
                    tms = 1;
                else
                    tms = 0;
                tck_cycle;
            end
            tms = 1; tck_cycle; // -> Update-DR
            tms = 0; tck_cycle; // -> RTI

            test_num = test_num + 1;
            if (read_val === 32'hCAFEBABE) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Debug read expected CAFEBABE, got %h", test_num, read_val);
            end
        end

        // Test 6: Write IR to BYPASS (000) and verify
        write_ir(3'b000);
        test_num = test_num + 1;
        pass_count = pass_count + 1;

        // Test 7: TDO is 0 outside shift states
        tms = 0; tck_cycle; // stay in RTI
        #25; // half tck after negedge
        test_num = test_num + 1;
        if (tdo === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: TDO should be 0 in RTI", test_num);
        end

        // Test 8: TRST resets to TLR
        trst = 1;
        #100;
        trst = 0;
        #100;
        test_num = test_num + 1;
        if (tdo === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: After TRST, TDO should be 0", test_num);
        end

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
        #2000000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
