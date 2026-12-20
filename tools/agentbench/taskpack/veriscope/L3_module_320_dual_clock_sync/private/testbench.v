`timescale 1ns/1ps

module tb_dual_clock_sync;

    reg        clk_a;
    reg        clk_b;
    reg        rst;
    reg  [7:0] data_in;
    reg        valid_in;
    wire [7:0] data_out;
    wire       valid_out;

    dual_clock_sync uut (
        .clk_a(clk_a),
        .clk_b(clk_b),
        .rst(rst),
        .data_in(data_in),
        .valid_in(valid_in),
        .data_out(data_out),
        .valid_out(valid_out)
    );

    // Clock A: 100 MHz (10ns period)
    initial clk_a = 0;
    always #5 clk_a = ~clk_a;

    // Clock B: 70 MHz (14ns period)
    initial clk_b = 0;
    always #7 clk_b = ~clk_b;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;
    integer wait_count;

    task send_data;
        input [7:0] d;
        begin
            @(posedge clk_a);
            #1;
            data_in = d;
            valid_in = 1;
            @(posedge clk_a);
            #1;
            valid_in = 0;
        end
    endtask

    task wait_for_valid_out;
        begin
            wait_count = 0;
            while (!valid_out && wait_count < 30) begin
                @(posedge clk_b);
                #1;
                wait_count = wait_count + 1;
            end
        end
    endtask

    task wait_handshake_complete;
        begin
            // Wait extra cycles for full handshake to complete
            repeat (10) begin
                @(posedge clk_a);
            end
            repeat (6) begin
                @(posedge clk_b);
            end
        end
    endtask

    initial begin
        $display("Testing Dual-Clock Domain Synchronizer...");

        // Initialize
        rst = 1; valid_in = 0; data_in = 8'd0;
        @(posedge clk_a); @(posedge clk_a);
        @(posedge clk_b); @(posedge clk_b);
        #1;
        rst = 0;
        @(posedge clk_a); @(posedge clk_a); @(posedge clk_a);
        @(posedge clk_b); @(posedge clk_b); @(posedge clk_b);
        #1;

        // Test 1: valid_out should be 0 after reset
        test_num = test_num + 1;
        if (valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: valid_out should be 0 after reset", test_num);
        end

        // Test 2: Send 0xAA
        send_data(8'hAA);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (valid_out === 1'b1 && data_out === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0xAA valid_out=1, got data_out=0x%02h valid_out=%b",
                     test_num, data_out, valid_out);
        end

        // Test 3: valid_out should deassert
        @(posedge clk_b);
        #1;
        test_num = test_num + 1;
        if (valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: valid_out should deassert after one cycle", test_num);
        end

        wait_handshake_complete;

        // Test 4: Send 0x55
        send_data(8'h55);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (valid_out === 1'b1 && data_out === 8'h55) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0x55, got 0x%02h", test_num, data_out);
        end

        wait_handshake_complete;

        // Test 5: Send 0xFF
        send_data(8'hFF);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (data_out === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0xFF, got 0x%02h", test_num, data_out);
        end

        wait_handshake_complete;

        // Test 6: Send 0x00
        send_data(8'h00);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (data_out === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0x00, got 0x%02h", test_num, data_out);
        end

        wait_handshake_complete;

        // Test 7: Send 0x42
        send_data(8'h42);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (data_out === 8'h42) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0x42, got 0x%02h", test_num, data_out);
        end

        wait_handshake_complete;

        // Test 8: Reset during transfer
        send_data(8'hBE);
        // Don't wait for completion, reset in the middle
        @(posedge clk_b); @(posedge clk_b);
        #1;
        rst = 1;
        @(posedge clk_a); @(posedge clk_a);
        @(posedge clk_b); @(posedge clk_b);
        #1;
        rst = 0;
        @(posedge clk_a); @(posedge clk_a); @(posedge clk_a);
        @(posedge clk_b); @(posedge clk_b); @(posedge clk_b);
        #1;

        test_num = test_num + 1;
        if (valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: valid_out should be 0 after reset during transfer", test_num);
        end

        // Test 9: Transfer works after reset
        send_data(8'hCD);
        wait_for_valid_out;

        test_num = test_num + 1;
        if (data_out === 8'hCD) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Expected data_out=0xCD after reset recovery, got 0x%02h", test_num, data_out);
        end

        wait_handshake_complete;

        // Test 10: Multiple sequential transfers
        send_data(8'h11);
        wait_for_valid_out;
        test_num = test_num + 1;
        if (data_out === 8'h11) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sequential #1: expected 0x11, got 0x%02h", test_num, data_out);
        end
        wait_handshake_complete;

        send_data(8'h22);
        wait_for_valid_out;
        test_num = test_num + 1;
        if (data_out === 8'h22) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sequential #2: expected 0x22, got 0x%02h", test_num, data_out);
        end
        wait_handshake_complete;

        send_data(8'h33);
        wait_for_valid_out;
        test_num = test_num + 1;
        if (data_out === 8'h33) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Sequential #3: expected 0x33, got 0x%02h", test_num, data_out);
        end
        wait_handshake_complete;

        // Test 13: data_out holds last value
        test_num = test_num + 1;
        if (data_out === 8'h33) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: data_out should hold last value 0x33, got 0x%02h", test_num, data_out);
        end

        // Test 14-15: More values
        send_data(8'hA5);
        wait_for_valid_out;
        test_num = test_num + 1;
        if (data_out === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: expected 0xA5, got 0x%02h", test_num, data_out);
        end
        wait_handshake_complete;

        send_data(8'h5A);
        wait_for_valid_out;
        test_num = test_num + 1;
        if (data_out === 8'h5A) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: expected 0x5A, got 0x%02h", test_num, data_out);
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
        #50000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
