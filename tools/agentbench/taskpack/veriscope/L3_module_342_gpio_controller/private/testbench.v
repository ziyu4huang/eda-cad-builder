`timescale 1ns/1ps

module tb_gpio_ctrl_8bit;

    reg        clk;
    reg        rst;
    reg  [1:0] addr;
    reg  [7:0] write_data;
    reg        write_en;
    wire [7:0] read_data;
    reg  [7:0] gpio_in;
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;

    gpio_ctrl_8bit uut (
        .clk(clk),
        .rst(rst),
        .addr(addr),
        .write_data(write_data),
        .write_en(write_en),
        .read_data(read_data),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out),
        .gpio_oe(gpio_oe)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_read;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (read_data === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got 0x%02h exp 0x%02h",
                         test_num, test_desc, read_data, expected);
            end
        end
    endtask

    task check_outputs;
        input [7:0] exp_out;
        input [7:0] exp_oe;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (gpio_out === exp_out && gpio_oe === exp_oe) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - gpio_out=0x%02h (exp 0x%02h), gpio_oe=0x%02h (exp 0x%02h)",
                         test_num, test_desc, gpio_out, exp_out, gpio_oe, exp_oe);
            end
        end
    endtask

    initial begin
        $display("Testing 8-bit GPIO Controller...");

        // Initialize
        rst = 1; addr = 0; write_data = 0; write_en = 0; gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        addr = 2'd0; #1;
        check_read(8'h00, "Reset: DATA=0");
        check_outputs(8'h00, 8'h00, "Reset: gpio_out=0, gpio_oe=0");

        // Release reset
        rst = 0;
        @(posedge clk); #1;

        // Test 2: Write DATA register
        addr = 2'd0; write_data = 8'hA5; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd0; #1;
        check_read(8'hA5, "Write DATA=0xA5");
        check_outputs(8'hA5, 8'h00, "gpio_out=0xA5 after DATA write");

        // Test 3: Write DIR register
        addr = 2'd1; write_data = 8'hFF; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd1; #1;
        check_read(8'hFF, "Write DIR=0xFF");
        check_outputs(8'hA5, 8'hFF, "gpio_oe=0xFF after DIR write");

        // Test 4: Read DATA register
        addr = 2'd0; #1;
        check_read(8'hA5, "Read DATA=0xA5");

        // Test 5: Read INPUT (synchronized)
        // Need to wait for synchronizer: 2 cycles
        gpio_in = 8'h3C;
        @(posedge clk); #1; // sync stage 1
        @(posedge clk); #1; // sync stage 2
        addr = 2'd2; #1;
        check_read(8'h3C, "Read INPUT after sync");

        // Test 6: Change input and verify sync delay
        gpio_in = 8'hFF;
        addr = 2'd2; #1;
        // Should still see old value (sync not complete yet)
        check_read(8'h3C, "INPUT still old before sync");

        @(posedge clk); #1; // 1 sync stage
        addr = 2'd2; #1;
        // After 1 clock, still old (need 2)
        check_read(8'h3C, "INPUT still old after 1 cycle");

        @(posedge clk); #1; // 2nd sync stage
        addr = 2'd2; #1;
        check_read(8'hFF, "INPUT updated after 2 cycles");

        // Test 7: Rising edge detection
        // gpio_in went from 0x3C to 0xFF
        // Rising edges on bits that were 0 and became 1: 0xFF & ~0x3C = 0xC3
        addr = 2'd3; #1;
        check_read(8'hC3, "INT_STAT rising edges 0x3C->0xFF = 0xC3");

        // Test 8: INT_STAT persists
        @(posedge clk); #1;
        addr = 2'd3; #1;
        check_read(8'hC3, "INT_STAT persists");

        // Test 9: Write-1-to-clear partial
        addr = 2'd3; write_data = 8'h03; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd3; #1;
        check_read(8'hC0, "INT_STAT W1C: clear 0x03 -> 0xC0");

        // Test 10: Write-1-to-clear remaining
        addr = 2'd3; write_data = 8'hC0; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd3; #1;
        check_read(8'h00, "INT_STAT W1C: clear 0xC0 -> 0x00");

        // Test 11: New rising edge detection
        gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1; // Wait for sync and prev update

        gpio_in = 8'h81; // Rising edge on bits 0 and 7
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1; // Wait for sync + edge detect
        addr = 2'd3; #1;
        check_read(8'h81, "INT_STAT new edges on bits 0,7");

        // Test 12: Writing to INPUT register has no effect
        addr = 2'd2; write_data = 8'hAA; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd2; #1;
        // Should still read gpio_in_sync2 value (0x81 from synchronizer)
        check_read(8'h81, "INPUT write has no effect");

        // Test 13: Verify DATA register unchanged after INPUT write attempt
        addr = 2'd0; #1;
        check_read(8'hA5, "DATA unchanged after INPUT write attempt");

        // Test 14: Write new DATA
        addr = 2'd0; write_data = 8'h55; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        check_outputs(8'h55, 8'hFF, "New DATA=0x55, DIR=0xFF");

        // Test 15: Change DIR to partial output
        addr = 2'd1; write_data = 8'h0F; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        check_outputs(8'h55, 8'h0F, "DIR=0x0F, lower 4 bits output");

        // Test 16: Reset clears all
        rst = 1;
        @(posedge clk); #1;
        addr = 2'd0; #1;
        check_read(8'h00, "Reset: DATA=0");
        addr = 2'd1; #1;
        check_read(8'h00, "Reset: DIR=0");
        addr = 2'd3; #1;
        check_read(8'h00, "Reset: INT_STAT=0");
        check_outputs(8'h00, 8'h00, "Reset: outputs=0");

        rst = 0;
        @(posedge clk); #1;

        // Test 17: Simultaneous edge and clear
        // Set up: gpio_in = 0, wait for sync
        gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Create edge on bit 0
        gpio_in = 8'h01;
        @(posedge clk); #1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        addr = 2'd3; #1;
        check_read(8'h01, "Edge on bit 0");

        // Now create edge on bit 1 while clearing bit 0
        gpio_in = 8'h03; // bit 1 rising edge (bit 0 stays 1, no new edge)
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Clear bit 0 in INT_STAT while bit 1 edge is captured
        addr = 2'd3; write_data = 8'h01; write_en = 1;
        @(posedge clk); #1;
        write_en = 0;
        addr = 2'd3; #1;
        check_read(8'h02, "Clear bit0, bit1 edge captured");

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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
