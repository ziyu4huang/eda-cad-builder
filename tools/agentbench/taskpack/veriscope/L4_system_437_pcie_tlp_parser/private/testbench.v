`timescale 1ns/1ps

module tb_tlp_parser;

    reg clk, rst;
    reg [31:0] header_in;
    reg header_valid;
    reg [1:0] header_seq;
    wire [4:0] tlp_type;
    wire [9:0] length;
    wire [15:0] requester_id;
    wire [31:0] address;
    wire parse_done;

    tlp_parser uut (
        .clk(clk), .rst(rst),
        .header_in(header_in),
        .header_valid(header_valid),
        .header_seq(header_seq),
        .tlp_type(tlp_type),
        .length(length),
        .requester_id(requester_id),
        .address(address),
        .parse_done(parse_done)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [4:0] exp_type;
        input [9:0] exp_len;
        input [15:0] exp_rid;
        input [31:0] exp_addr;
        input exp_done;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (tlp_type !== exp_type || length !== exp_len ||
                requester_id !== exp_rid || address !== exp_addr ||
                parse_done !== exp_done) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  type=%h(%h) len=%h(%h) rid=%h(%h) addr=%h(%h) done=%b(%b)",
                         tlp_type, exp_type, length, exp_len,
                         requester_id, exp_rid, address, exp_addr,
                         parse_done, exp_done);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    task send_dw;
        input [1:0] seq;
        input [31:0] data;
        begin
            header_in = data;
            header_valid = 1;
            header_seq = seq;
            @(posedge clk); #1;
            header_valid = 0;
        end
    endtask

    initial begin
        $display("Testing PCIe TLP Header Parser...");

        rst = 1; header_in = 0; header_valid = 0; header_seq = 0;
        @(posedge clk); #1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;

        // Test 1: 3-DW Memory Read (type=0x00, Fmt=00)
        // DW0: Fmt=00, Type=00000, Length=4
        // Bits: [31:30]=00, [29]=0(no data), [28:24]=00000, [9:0]=0x004
        send_dw(2'b00, {2'b00, 1'b0, 5'b00000, 14'b0, 10'd4});
        // DW1: Requester ID = 0x0102, Tag=0x03, BE=0xFF
        send_dw(2'b01, {16'h0102, 8'h03, 8'hFF});
        // DW2: Address = 0x1000_0000
        send_dw(2'b10, 32'h10000000);
        check(5'b00000, 10'd4, 16'h0102, 32'h10000000, 1'b1, "3DW MemRd parse_done");

        // Test 2: parse_done should clear next cycle
        @(posedge clk); #1;
        check(5'b00000, 10'd4, 16'h0102, 32'h10000000, 1'b0, "parse_done cleared");

        // Test 3: 4-DW Memory Read (type=0x00, Fmt=01)
        // DW0: Fmt=01 (4DW no data), Type=00000, Length=8
        send_dw(2'b00, {2'b01, 1'b0, 5'b00000, 14'b0, 10'd8});
        // DW1: Requester ID = 0xABCD
        send_dw(2'b01, {16'hABCD, 8'h00, 8'h0F});
        // DW2: Upper address (ignored by our parser)
        send_dw(2'b10, 32'h00000001);
        // Should not be done yet (4DW)
        check(5'b00000, 10'd8, 16'hABCD, 32'h10000000, 1'b0, "4DW not done after DW2");
        // DW3: Lower address = 0xDEAD_BEE0
        send_dw(2'b11, 32'hDEADBEE0);
        check(5'b00000, 10'd8, 16'hABCD, 32'hDEADBEE0, 1'b1, "4DW MemRd parse_done");

        // Test 4: 3-DW Memory Write (type=0x00, Fmt=10 = 3DW with data)
        send_dw(2'b00, {2'b10, 1'b1, 5'b00000, 14'b0, 10'd1});
        send_dw(2'b01, {16'h5678, 8'hAA, 8'hFF});
        send_dw(2'b10, 32'hCAFE0000);
        check(5'b00000, 10'd1, 16'h5678, 32'hCAFE0000, 1'b1, "3DW MemWr done");

        // Test 5: Config Read (type=00100, Fmt=00)
        send_dw(2'b00, {2'b00, 1'b0, 5'b00100, 14'b0, 10'd1});
        send_dw(2'b01, {16'h1234, 8'h55, 8'h0F});
        send_dw(2'b10, 32'h00000100);
        check(5'b00100, 10'd1, 16'h1234, 32'h00000100, 1'b1, "CfgRd type and done");

        // Test 6: IO Write (type=00010, Fmt=10 = 3DW with data)
        send_dw(2'b00, {2'b10, 1'b1, 5'b00010, 14'b0, 10'd1});
        send_dw(2'b01, {16'hBEEF, 8'h00, 8'hFF});
        send_dw(2'b10, 32'h0000FF00);
        check(5'b00010, 10'd1, 16'hBEEF, 32'h0000FF00, 1'b1, "IOWr done");

        // Test 7: Length = 0 (means 1024 DW)
        send_dw(2'b00, {2'b00, 1'b0, 5'b00000, 14'b0, 10'd0});
        send_dw(2'b01, {16'hAAAA, 16'h0});
        send_dw(2'b10, 32'h80000000);
        check(5'b00000, 10'd0, 16'hAAAA, 32'h80000000, 1'b1, "Length=0 parse done");

        // Test 8: 4-DW with type=10000
        send_dw(2'b00, {2'b11, 1'b1, 5'b10000, 14'b0, 10'd16});
        send_dw(2'b01, {16'h9999, 8'h00, 8'h00});
        send_dw(2'b10, 32'hFFFFFFFF); // upper addr
        send_dw(2'b11, 32'h00001000);
        check(5'b10000, 10'd16, 16'h9999, 32'h00001000, 1'b1, "4DW type=10000 done");

        // Test 9: Address alignment (lower 2 bits cleared)
        send_dw(2'b00, {2'b00, 1'b0, 5'b00000, 14'b0, 10'd1});
        send_dw(2'b01, {16'h0001, 16'h0});
        send_dw(2'b10, 32'hDEADBEEF); // lower 2 bits = 11, should be masked
        check(5'b00000, 10'd1, 16'h0001, 32'hDEADBEEC, 1'b1, "Addr alignment");

        // Test 10: Reset mid-parse
        send_dw(2'b00, {2'b00, 1'b0, 5'b00001, 14'b0, 10'd2});
        rst = 1;
        @(posedge clk); #1;
        rst = 0;
        @(posedge clk); #1;
        check(5'b00000, 10'd0, 16'h0000, 32'h00000000, 1'b0, "After reset all zero");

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

    initial begin
        #500000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
