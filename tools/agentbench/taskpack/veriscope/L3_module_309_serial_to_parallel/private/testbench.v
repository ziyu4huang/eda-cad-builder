`timescale 1ns/1ps

module tb_serial_to_parallel_8;

    reg clk;
    reg rst;
    reg serial_in;
    reg valid_in;
    wire [7:0] parallel_out;
    wire valid_out;

    serial_to_parallel_8 uut (
        .clk(clk),
        .rst(rst),
        .serial_in(serial_in),
        .valid_in(valid_in),
        .parallel_out(parallel_out),
        .valid_out(valid_out)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    always #5 clk = ~clk;

    task send_byte;
        input [7:0] data;
        integer j;
        begin
            for (j = 7; j >= 0; j = j - 1) begin
                serial_in = data[j];
                valid_in = 1;
                @(posedge clk); #1;
            end
            valid_in = 0;
        end
    endtask

    task check_byte;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (parallel_out === expected && valid_out === 1'b1) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - pout=%h(exp %h) vout=%b(exp 1)",
                         test_num, test_desc, parallel_out, expected, valid_out);
            end
        end
    endtask

    task check_no_valid;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (valid_out === 1'b0) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - valid_out=%b(exp 0)", test_num, test_desc, valid_out);
            end
        end
    endtask

    integer i;

    initial begin
        $display("Testing 8-bit Serial to Parallel Converter...");
        clk = 0;
        rst = 0;
        serial_in = 0;
        valid_in = 0;

        // Test 1: Reset
        rst = 1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (parallel_out === 8'd0 && valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: reset - pout=%h vout=%b", test_num, parallel_out, valid_out);
        end
        rst = 0;
        @(posedge clk); #1;

        // Test 2: Send byte 0xA5
        send_byte(8'hA5);
        // After the 8th bit was clocked on the last posedge in send_byte,
        // valid_out should be high now
        check_byte(8'hA5, "byte A5");
        // Next cycle valid_out should drop
        @(posedge clk); #1;
        check_no_valid("valid_out drops after A5");

        // Test 3: Send byte 0x3C
        send_byte(8'h3C);
        check_byte(8'h3C, "byte 3C");
        @(posedge clk); #1;
        check_no_valid("valid_out drops after 3C");

        // Test 4: Send byte 0xFF
        send_byte(8'hFF);
        check_byte(8'hFF, "byte FF");
        @(posedge clk); #1;
        check_no_valid("valid_out drops after FF");

        // Test 5: Send byte 0x00
        send_byte(8'h00);
        check_byte(8'h00, "byte 00");
        @(posedge clk); #1;
        check_no_valid("valid_out drops after 00");

        // Test 6: Send with gaps (valid_in not always high)
        // Send 0x5A with gaps between bits
        serial_in = 1; valid_in = 1; @(posedge clk); #1; // bit 7 = 0 -> wait, 0x5A = 01011010
        valid_in = 0; @(posedge clk); #1; // gap
        check_no_valid("gap no valid");

        // Actually send 0x5A = 01011010 properly with gaps
        rst = 1; @(posedge clk); #1; rst = 0; @(posedge clk); #1;

        // bit 7 = 0
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        valid_in = 0; @(posedge clk); #1; // gap
        check_no_valid("5A gap after bit7");
        // bit 6 = 1
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        // bit 5 = 0
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        valid_in = 0; @(posedge clk); #1; // gap
        check_no_valid("5A gap after bit5");
        // bit 4 = 1
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        // bit 3 = 1
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        // bit 2 = 0
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        valid_in = 0; @(posedge clk); #1; // gap
        check_no_valid("5A gap after bit2");
        // bit 1 = 1
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        // bit 0 = 0
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        check_byte(8'h5A, "byte 5A with gaps");
        valid_in = 0;
        @(posedge clk); #1;
        check_no_valid("valid_out drops after 5A");

        // Test 7: Back-to-back bytes
        rst = 1; @(posedge clk); #1; rst = 0;
        // Send two bytes back-to-back: 0x12 then 0x34
        // 0x12 = 00010010, 0x34 = 00110100
        // Byte 1: 0x12
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        check_byte(8'h12, "back-to-back byte 12");
        // Byte 2: 0x34 immediately follows
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        check_no_valid("valid drops between b2b bytes");
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        check_byte(8'h34, "back-to-back byte 34");
        valid_in = 0;

        // Test 8: Reset mid-byte
        @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        serial_in = 0; valid_in = 1; @(posedge clk); #1;
        serial_in = 1; valid_in = 1; @(posedge clk); #1;
        // Reset in the middle
        rst = 1; @(posedge clk); #1;
        test_num = test_num + 1;
        if (parallel_out === 8'd0 && valid_out === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: mid-byte reset - pout=%h vout=%b", test_num, parallel_out, valid_out);
        end
        rst = 0;
        valid_in = 0;
        @(posedge clk); #1;

        // After reset, send a full byte 0xC3 to make sure counter reset
        send_byte(8'hC3);
        check_byte(8'hC3, "byte C3 after mid-reset");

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

endmodule
