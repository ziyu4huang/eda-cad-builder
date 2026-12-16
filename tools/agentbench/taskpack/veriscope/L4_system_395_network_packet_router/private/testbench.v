`timescale 1ns/1ps

module tb_packet_router_4port;

    reg clk;
    reg rst;
    reg [7:0] in_data;
    reg in_valid;
    wire in_ready;
    wire [7:0] out_data_0, out_data_1, out_data_2, out_data_3;
    wire [3:0] out_valid;

    packet_router_4port uut (
        .clk(clk),
        .rst(rst),
        .in_data(in_data),
        .in_valid(in_valid),
        .in_ready(in_ready),
        .out_data_0(out_data_0),
        .out_data_1(out_data_1),
        .out_data_2(out_data_2),
        .out_data_3(out_data_3),
        .out_valid(out_valid)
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

    // Helper: send one byte
    task send_byte;
        input [7:0] data;
        begin
            in_data = data;
            in_valid = 1'b1;
            @(posedge clk);
            #1;
        end
    endtask

    // Helper: idle one cycle
    task idle_cycle;
        begin
            in_valid = 1'b0;
            in_data = 8'd0;
            @(posedge clk);
            #1;
        end
    endtask

    initial begin
        $display("Testing 4-Port Packet Router...");

        // Initialize
        rst = 1; in_data = 8'd0; in_valid = 0;
        @(posedge clk); @(posedge clk);
        #1;

        // Check reset state
        check({63'd0, in_ready}, {63'd0, 1'b1}, "Reset: in_ready=1");
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Reset: out_valid=0");

        rst = 0;
        @(posedge clk);
        #1;

        // === Test 1: Header-only packet to port 0 (payload_len=0) ===
        // Header: dest=0, len=0 -> 8'b00_000000 = 0x00
        send_byte(8'h00);
        check({60'd0, out_valid}, {60'd0, 4'b0001}, "Port0 hdr: out_valid[0]=1");
        check({56'd0, out_data_0}, {56'd0, 8'h00}, "Port0 hdr: data=0x00");
        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Port0 done: out_valid=0");

        // === Test 2: Packet to port 1 with 3 payload bytes ===
        // Header: dest=1, len=3 -> 8'b01_000011 = 0x43
        send_byte(8'h43);
        check({60'd0, out_valid}, {60'd0, 4'b0010}, "Port1 hdr: out_valid[1]=1");
        check({56'd0, out_data_1}, {56'd0, 8'h43}, "Port1 hdr: data=0x43");

        send_byte(8'hAA);
        check({60'd0, out_valid}, {60'd0, 4'b0010}, "Port1 pay0: valid[1]=1");
        check({56'd0, out_data_1}, {56'd0, 8'hAA}, "Port1 pay0: data=0xAA");

        send_byte(8'hBB);
        check({60'd0, out_valid}, {60'd0, 4'b0010}, "Port1 pay1: valid[1]=1");
        check({56'd0, out_data_1}, {56'd0, 8'hBB}, "Port1 pay1: data=0xBB");

        send_byte(8'hCC);
        check({60'd0, out_valid}, {60'd0, 4'b0010}, "Port1 pay2: valid[1]=1");
        check({56'd0, out_data_1}, {56'd0, 8'hCC}, "Port1 pay2: data=0xCC");

        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Port1 done: out_valid=0");

        // === Test 3: Packet to port 2 with 1 payload byte ===
        // Header: dest=2, len=1 -> 8'b10_000001 = 0x81
        send_byte(8'h81);
        check({60'd0, out_valid}, {60'd0, 4'b0100}, "Port2 hdr: valid[2]=1");
        check({56'd0, out_data_2}, {56'd0, 8'h81}, "Port2 hdr: data=0x81");

        send_byte(8'hDD);
        check({60'd0, out_valid}, {60'd0, 4'b0100}, "Port2 pay0: valid[2]=1");
        check({56'd0, out_data_2}, {56'd0, 8'hDD}, "Port2 pay0: data=0xDD");

        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Port2 done: out_valid=0");

        // === Test 4: Packet to port 3 with 2 payload bytes ===
        // Header: dest=3, len=2 -> 8'b11_000010 = 0xC2
        send_byte(8'hC2);
        check({60'd0, out_valid}, {60'd0, 4'b1000}, "Port3 hdr: valid[3]=1");
        check({56'd0, out_data_3}, {56'd0, 8'hC2}, "Port3 hdr: data=0xC2");

        send_byte(8'h11);
        check({60'd0, out_valid}, {60'd0, 4'b1000}, "Port3 pay0: valid[3]=1");
        check({56'd0, out_data_3}, {56'd0, 8'h11}, "Port3 pay0: data=0x11");

        send_byte(8'h22);
        check({60'd0, out_valid}, {60'd0, 4'b1000}, "Port3 pay1: valid[3]=1");
        check({56'd0, out_data_3}, {56'd0, 8'h22}, "Port3 pay1: data=0x22");

        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Port3 done: out_valid=0");

        // === Test 5: Pause mid-packet (in_valid deasserted) ===
        // Header: dest=0, len=2 -> 8'b00_000010 = 0x02
        send_byte(8'h02);
        check({60'd0, out_valid}, {60'd0, 4'b0001}, "Pause hdr: valid[0]=1");

        // Deassert in_valid for 2 cycles
        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Pause gap1: valid=0");
        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Pause gap2: valid=0");

        // Resume with payload
        send_byte(8'hEE);
        check({60'd0, out_valid}, {60'd0, 4'b0001}, "Pause resume0: valid[0]=1");
        check({56'd0, out_data_0}, {56'd0, 8'hEE}, "Pause resume0: data=0xEE");

        send_byte(8'hFF);
        check({60'd0, out_valid}, {60'd0, 4'b0001}, "Pause resume1: valid[0]=1");
        check({56'd0, out_data_0}, {56'd0, 8'hFF}, "Pause resume1: data=0xFF");

        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Pause pkt done: valid=0");

        // === Test 6: Back-to-back packets to different ports ===
        // Packet to port 0 (len=0), immediately followed by port 3 (len=1)
        send_byte(8'h00); // port 0, len 0
        check({60'd0, out_valid}, {60'd0, 4'b0001}, "B2B pkt0 hdr: valid[0]=1");

        send_byte(8'hC1); // port 3, len 1
        check({60'd0, out_valid}, {60'd0, 4'b1000}, "B2B pkt1 hdr: valid[3]=1");
        check({56'd0, out_data_3}, {56'd0, 8'hC1}, "B2B pkt1 hdr: data=0xC1");

        send_byte(8'h55); // payload for port 3
        check({60'd0, out_valid}, {60'd0, 4'b1000}, "B2B pkt1 pay: valid[3]=1");
        check({56'd0, out_data_3}, {56'd0, 8'h55}, "B2B pkt1 pay: data=0x55");

        idle_cycle;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "B2B done: valid=0");

        // === Test 7: in_ready stays high during packet ===
        send_byte(8'h42); // port 1, len 2
        check({63'd0, in_ready}, {63'd0, 1'b1}, "Ready: high during hdr");
        send_byte(8'hA0);
        check({63'd0, in_ready}, {63'd0, 1'b1}, "Ready: high during pay0");
        send_byte(8'hB0);
        check({63'd0, in_ready}, {63'd0, 1'b1}, "Ready: high during pay1");
        idle_cycle;

        // === Test 8: Reset mid-packet ===
        send_byte(8'h83); // port 2, len 3
        send_byte(8'h01); // payload byte 0
        // Reset!
        rst = 1;
        @(posedge clk);
        #1;
        check({60'd0, out_valid}, {60'd0, 4'b0000}, "Rst mid: valid=0");
        check({63'd0, in_ready}, {63'd0, 1'b1}, "Rst mid: ready=1");
        rst = 0;
        @(posedge clk);
        #1;

        // Should be able to accept new packet immediately
        send_byte(8'h41); // port 1, len 1
        check({60'd0, out_valid}, {60'd0, 4'b0010}, "Post-rst hdr: valid[1]=1");
        check({56'd0, out_data_1}, {56'd0, 8'h41}, "Post-rst hdr: data=0x41");
        send_byte(8'h99);
        check({56'd0, out_data_1}, {56'd0, 8'h99}, "Post-rst pay: data=0x99");
        idle_cycle;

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
