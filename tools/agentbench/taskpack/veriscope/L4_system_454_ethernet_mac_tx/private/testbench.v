`timescale 1ns/1ps

module tb_eth_mac_tx;

    reg clk, rst;
    reg [7:0] tx_data;
    reg tx_valid, tx_last;
    wire tx_ready;
    wire [7:0] gmii_txd;
    wire gmii_tx_en;

    eth_mac_tx uut (
        .clk(clk),
        .rst(rst),
        .tx_data(tx_data),
        .tx_valid(tx_valid),
        .tx_last(tx_last),
        .tx_ready(tx_ready),
        .gmii_txd(gmii_txd),
        .gmii_tx_en(gmii_tx_en)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // Capture output frame
    reg [7:0] frame [0:255];
    integer frame_len;

    task capture_frame;
        integer timeout;
        begin
            frame_len = 0;
            timeout = 0;
            // Wait for gmii_tx_en to go high
            while (!gmii_tx_en && timeout < 500) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            // Capture while tx_en is high
            while (gmii_tx_en && timeout < 500) begin
                frame[frame_len] = gmii_txd;
                frame_len = frame_len + 1;
                @(posedge clk); #1;
                timeout = timeout + 1;
            end
        end
    endtask

    integer idx;

    initial begin
        $display("Testing Ethernet MAC Transmitter...");

        rst = 1; tx_data = 0; tx_valid = 0; tx_last = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 1: Reset state
        test_num = test_num + 1;
        if (gmii_tx_en === 1'b0 && gmii_txd === 8'd0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state", test_num);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 2: Send a 1-byte payload and capture frame
        // First, send the single byte
        tx_data = 8'hAA;
        tx_valid = 1;
        tx_last = 1;
        @(posedge clk); #1;
        tx_valid = 0;
        tx_last = 0;

        // Now capture the GMII output
        capture_frame;

        // Check preamble (7 bytes of 0x55)
        test_num = test_num + 1;
        begin : check_preamble
            reg preamble_ok;
            integer p;
            preamble_ok = 1'b1;
            for (p = 0; p < 7; p = p + 1) begin
                if (frame[p] !== 8'h55) preamble_ok = 1'b0;
            end
            if (preamble_ok) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Preamble check failed", test_num);
                for (p = 0; p < 7; p = p + 1)
                    $display("  frame[%0d] = %h", p, frame[p]);
            end
        end

        // Test 3: Check SFD
        test_num = test_num + 1;
        if (frame[7] === 8'hD5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: SFD expected D5, got %h", test_num, frame[7]);
        end

        // Test 4: Check first payload byte
        test_num = test_num + 1;
        if (frame[8] === 8'hAA) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Payload byte expected AA, got %h", test_num, frame[8]);
        end

        // Test 5: Check padding (bytes 9 through 53 should be 0x00 for 45 pad bytes)
        test_num = test_num + 1;
        begin : check_padding
            reg pad_ok;
            integer p;
            pad_ok = 1'b1;
            for (p = 9; p < 54; p = p + 1) begin
                if (frame[p] !== 8'h00) pad_ok = 1'b0;
            end
            if (pad_ok) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: Padding bytes not all zero", test_num);
            end
        end

        // Test 6: Frame length should be 7(preamble)+1(SFD)+46(payload+pad)+4(FCS) = 58
        test_num = test_num + 1;
        if (frame_len == 58) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Frame length = %0d, expected 58", test_num, frame_len);
        end

        @(posedge clk); #1;
        @(posedge clk); #1;

        // Test 7: tx_ready should be 1 in IDLE
        test_num = test_num + 1;
        if (tx_ready === 1'b1) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: tx_ready should be 1 in IDLE", test_num);
        end

        // Test 8: Send a multi-byte payload (4 bytes)
        // We need to capture the frame from the very start (preamble) while
        // also feeding payload bytes when tx_ready goes high.
        // Strategy: send first byte, then capture frame inline while feeding
        // remaining bytes when ready.
        tx_data = 8'h01;
        tx_valid = 1;
        tx_last = 0;
        @(posedge clk); #1;
        tx_valid = 0;
        tx_last = 0;

        begin : multi_byte_test
            integer timeout;
            integer bytes_sent; // 1 already sent (first byte latched)
            reg all_sent;
            bytes_sent = 1;
            all_sent = 1'b0;
            frame_len = 0;
            timeout = 0;

            // Wait for gmii_tx_en to go high (frame start)
            while (!gmii_tx_en && timeout < 500) begin
                @(posedge clk); #1;
                timeout = timeout + 1;
            end

            // Capture while tx_en is high, feeding data when ready
            while (gmii_tx_en && timeout < 500) begin
                frame[frame_len] = gmii_txd;
                frame_len = frame_len + 1;

                // Feed next byte if tx_ready and we have more to send
                if (tx_ready && !all_sent) begin
                    bytes_sent = bytes_sent + 1;
                    case (bytes_sent)
                        2: begin tx_data = 8'h02; tx_valid = 1; tx_last = 0; end
                        3: begin tx_data = 8'h03; tx_valid = 1; tx_last = 0; end
                        4: begin tx_data = 8'h04; tx_valid = 1; tx_last = 1; all_sent = 1'b1; end
                        default: begin tx_valid = 0; tx_last = 0; end
                    endcase
                end else begin
                    tx_valid = 0;
                    tx_last = 0;
                end

                @(posedge clk); #1;
                timeout = timeout + 1;
            end
            tx_valid = 0;
            tx_last = 0;
        end

        // Check it has the right payload at positions 8-11
        test_num = test_num + 1;
        if (frame[8] === 8'h01 && frame[9] === 8'h02 &&
            frame[10] === 8'h03 && frame[11] === 8'h04) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Multi-byte payload check failed: %h %h %h %h",
                test_num, frame[8], frame[9], frame[10], frame[11]);
        end

        // Test 9: Still should be 58 bytes (4 payload + 42 pad + preamble/sfd/fcs)
        test_num = test_num + 1;
        if (frame_len == 58) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Multi-byte frame length = %0d, expected 58", test_num, frame_len);
        end

        // Test 10: gmii_tx_en should be 0 after frame
        test_num = test_num + 1;
        if (gmii_tx_en === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: gmii_tx_en should be 0 after frame", test_num);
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
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
