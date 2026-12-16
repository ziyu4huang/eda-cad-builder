`timescale 1ns/1ps

module tb_dual_port_ram_64x8;
    reg clk;
    reg we_a, we_b;
    reg [5:0] addr_a, addr_b;
    reg [7:0] din_a, din_b;
    wire [7:0] dout_a, dout_b;

    dual_port_ram_64x8 uut(
        .clk(clk),
        .we_a(we_a), .we_b(we_b),
        .addr_a(addr_a), .addr_b(addr_b),
        .din_a(din_a), .din_b(din_b),
        .dout_a(dout_a), .dout_b(dout_b)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_a;
        input [7:0] expected;
        begin
            test_num = test_num + 1;
            if (dout_a === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: dout_a=%h expected=%h (time=%0t)", test_num, dout_a, expected, $time);
            end
        end
    endtask

    task check_b;
        input [7:0] expected;
        begin
            test_num = test_num + 1;
            if (dout_b === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: dout_b=%h expected=%h (time=%0t)", test_num, dout_b, expected, $time);
            end
        end
    endtask

    task write_cycle_a;
        input [5:0] addr;
        input [7:0] data;
        begin
            we_a = 1; addr_a = addr; din_a = data;
            we_b = 0; addr_b = 0; din_b = 0;
            @(posedge clk); #1;
            we_a = 0;
        end
    endtask

    task write_cycle_b;
        input [5:0] addr;
        input [7:0] data;
        begin
            we_b = 1; addr_b = addr; din_b = data;
            we_a = 0; addr_a = 0; din_a = 0;
            @(posedge clk); #1;
            we_b = 0;
        end
    endtask

    task read_cycle_a;
        input [5:0] addr;
        begin
            we_a = 0; addr_a = addr;
            we_b = 0;
            @(posedge clk); #1;
        end
    endtask

    task read_cycle_b;
        input [5:0] addr;
        begin
            we_b = 0; addr_b = addr;
            we_a = 0;
            @(posedge clk); #1;
        end
    endtask

    initial begin
        $display("Testing Dual-Port RAM (64x8)...");
        we_a = 0; we_b = 0; addr_a = 0; addr_b = 0; din_a = 0; din_b = 0;
        @(posedge clk); #1;

        // Test 1-2: Write from port A, read from port A
        write_cycle_a(6'd0, 8'hAA);
        read_cycle_a(6'd0);
        check_a(8'hAA);

        // Test 3: Write from port A addr 1
        write_cycle_a(6'd1, 8'h55);
        read_cycle_a(6'd1);
        check_a(8'h55);

        // Test 4-5: Write from port B, read from port B
        write_cycle_b(6'd2, 8'hBB);
        read_cycle_b(6'd2);
        check_b(8'hBB);

        // Test 6: Write from port B addr 3
        write_cycle_b(6'd3, 8'hCC);
        read_cycle_b(6'd3);
        check_b(8'hCC);

        // Test 7-8: Write from A, read from B (cross-port)
        write_cycle_a(6'd4, 8'hDE);
        // Now read addr 4 from port B
        we_a = 0; we_b = 0; addr_b = 6'd4;
        @(posedge clk); #1;
        check_b(8'hDE);

        // Test 9: Write from B, read from A (cross-port)
        write_cycle_b(6'd5, 8'hEF);
        we_a = 0; we_b = 0; addr_a = 6'd5;
        @(posedge clk); #1;
        check_a(8'hEF);

        // Test 10-11: Simultaneous write to different addresses
        we_a = 1; addr_a = 6'd10; din_a = 8'h11;
        we_b = 1; addr_b = 6'd11; din_b = 8'h22;
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // Read back both
        addr_a = 6'd10; addr_b = 6'd11;
        @(posedge clk); #1;
        check_a(8'h11);
        check_b(8'h22);

        // Test 12-13: Simultaneous write to SAME address - port A wins
        we_a = 1; addr_a = 6'd20; din_a = 8'hAA;
        we_b = 1; addr_b = 6'd20; din_b = 8'hBB;
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // Read back from both ports
        addr_a = 6'd20; addr_b = 6'd20;
        @(posedge clk); #1;
        check_a(8'hAA);  // Port A priority
        check_b(8'hAA);  // Should also be AA

        // Test 14: Write multiple locations from port A
        write_cycle_a(6'd30, 8'h30);
        write_cycle_a(6'd31, 8'h31);
        write_cycle_a(6'd32, 8'h32);
        // Read back
        read_cycle_a(6'd30);
        check_a(8'h30);

        // Test 15
        read_cycle_a(6'd31);
        check_a(8'h31);

        // Test 16
        read_cycle_a(6'd32);
        check_a(8'h32);

        // Test 17: Overwrite location and verify
        write_cycle_a(6'd0, 8'hFF);
        read_cycle_b(6'd0);
        check_b(8'hFF);  // Was AA, now FF

        // Test 18: Write from B and overwrite from A
        write_cycle_b(6'd40, 8'h40);
        write_cycle_a(6'd40, 8'h41);
        read_cycle_a(6'd40);
        check_a(8'h41);

        // Test 19-20: Simultaneous read from same address
        write_cycle_a(6'd50, 8'h99);
        addr_a = 6'd50; addr_b = 6'd50;
        we_a = 0; we_b = 0;
        @(posedge clk); #1;
        check_a(8'h99);
        check_b(8'h99);

        // Test 21-22: Edge addresses
        write_cycle_a(6'd63, 8'hFE);
        read_cycle_b(6'd63);
        check_b(8'hFE);

        write_cycle_b(6'd0, 8'h01);
        read_cycle_a(6'd0);
        check_a(8'h01);

        // Test 23: Read-first behavior: read old value when writing
        // Write 0x77 to addr 15
        write_cycle_a(6'd15, 8'h77);
        // Now write 0x88 and read at same time on port A
        we_a = 1; addr_a = 6'd15; din_a = 8'h88;
        we_b = 0;
        @(posedge clk); #1;
        check_a(8'h77);  // Should read OLD value (0x77), write 0x88

        // Test 24: Verify the write from above took effect
        we_a = 0;
        addr_a = 6'd15;
        @(posedge clk); #1;
        check_a(8'h88);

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
