`timescale 1ns/1ps

module tb_dpram_64x32_be;

    reg clk;
    reg [5:0] addr_a, addr_b;
    reg [31:0] data_in_a, data_in_b;
    reg we_a, we_b;
    reg [3:0] be_a, be_b;
    wire [31:0] data_out_a, data_out_b;

    dpram_64x32_be uut (
        .clk(clk),
        .addr_a(addr_a),
        .addr_b(addr_b),
        .data_in_a(data_in_a),
        .data_in_b(data_in_b),
        .we_a(we_a),
        .we_b(we_b),
        .be_a(be_a),
        .be_b(be_b),
        .data_out_a(data_out_a),
        .data_out_b(data_out_b)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check_a;
        input [31:0] exp;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out_a === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  data_out_a=%08h (exp %08h)", data_out_a, exp);
            end
        end
    endtask

    task check_b;
        input [31:0] exp;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out_b === exp) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  data_out_b=%08h (exp %08h)", data_out_b, exp);
            end
        end
    endtask

    task check_ab;
        input [31:0] exp_a;
        input [31:0] exp_b;
        input [255:0] desc;
        begin
            test_num = test_num + 1;
            if (data_out_a === exp_a && data_out_b === exp_b) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, desc);
                $display("  out_a=%08h (exp %08h), out_b=%08h (exp %08h)",
                         data_out_a, exp_a, data_out_b, exp_b);
            end
        end
    endtask

    initial begin
        $display("Testing Dual-Port RAM 64x32 with Byte Enables...");

        // Initialize signals
        addr_a = 0; addr_b = 0;
        data_in_a = 0; data_in_b = 0;
        we_a = 0; we_b = 0;
        be_a = 0; be_b = 0;

        // Read initial state (should be 0)
        addr_a = 6'd0; addr_b = 6'd1;
        we_a = 0; we_b = 0;
        @(posedge clk); #1;
        check_ab(32'h0, 32'h0, "Initial read zeros");

        // Write full word via port A
        addr_a = 6'd0; data_in_a = 32'hDEADBEEF; we_a = 1; be_a = 4'hF;
        addr_b = 6'd1; we_b = 0; be_b = 0;
        @(posedge clk); #1;
        we_a = 0;
        // Port A write-first: should see new data
        check_a(32'hDEADBEEF, "PortA write-first read DEADBEEF");

        // Read back from port B
        addr_b = 6'd0; we_b = 0;
        @(posedge clk); #1;
        check_b(32'hDEADBEEF, "PortB read back DEADBEEF");

        // Write via port B to different address
        addr_b = 6'd2; data_in_b = 32'hCAFEBABE; we_b = 1; be_b = 4'hF;
        addr_a = 6'd2; we_a = 0;
        @(posedge clk); #1;
        we_b = 0;
        // Port B read: should see old data (before write)
        // addr_b=2 was 0 before, Port B reads old = 0
        check_b(32'h00000000, "PortB read-old during write");

        // Now read addr 2 from port A (write-first on A, but A didn't write)
        addr_a = 6'd2; we_a = 0;
        @(posedge clk); #1;
        check_a(32'hCAFEBABE, "PortA read CAFEBABE from addr 2");

        // Byte-enable write: write only byte 0 and byte 2
        addr_a = 6'd5; data_in_a = 32'h00FF00FF; we_a = 1; be_a = 4'b0101;
        @(posedge clk); #1;
        we_a = 0;
        // addr 5 was 0, write byte0=0xFF, byte2=0xFF => 0x00FF00FF
        check_a(32'h00FF00FF, "Byte enable write be=0101");

        // Now write byte 1 and byte 3
        addr_a = 6'd5; data_in_a = 32'hAA55AA55; we_a = 1; be_a = 4'b1010;
        @(posedge clk); #1;
        we_a = 0;
        // byte0=0xFF (untouched), byte1=0xAA, byte2=0xFF (untouched), byte3=0xAA
        check_a(32'hAAFFAAFF, "Byte enable merge be=1010");

        // Write with be=0 (no byte enabled) - should not write
        addr_a = 6'd5; data_in_a = 32'hFFFFFFFF; we_a = 1; be_a = 4'b0000;
        @(posedge clk); #1;
        we_a = 0;
        check_a(32'hAAFFAAFF, "Write with be=0 no effect");

        // Port A and B write to different addresses simultaneously
        addr_a = 6'd10; data_in_a = 32'h11111111; we_a = 1; be_a = 4'hF;
        addr_b = 6'd11; data_in_b = 32'h22222222; we_b = 1; be_b = 4'hF;
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // Port A: write-first, reads 11111111
        check_a(32'h11111111, "Simultaneous write diff addr: A reads new");
        // Port B: reads old = 0
        check_b(32'h00000000, "Simultaneous write diff addr: B reads old");

        // Verify both wrote
        addr_a = 6'd10; addr_b = 6'd11;
        @(posedge clk); #1;
        check_ab(32'h11111111, 32'h22222222, "Both writes succeeded");

        // Write collision: both ports write same address, A wins
        addr_a = 6'd20; data_in_a = 32'hAAAAAAAA; we_a = 1; be_a = 4'hF;
        addr_b = 6'd20; data_in_b = 32'hBBBBBBBB; we_b = 1; be_b = 4'hF;
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // Port A wins
        addr_a = 6'd20; addr_b = 6'd20;
        @(posedge clk); #1;
        check_a(32'hAAAAAAAA, "Write collision: A wins full word");

        // Partial collision: A writes bytes 0,1; B writes bytes 2,3
        // First clear addr 30
        addr_a = 6'd30; data_in_a = 32'h0; we_a = 1; be_a = 4'hF;
        @(posedge clk); #1;
        we_a = 0;
        // Now partial collision
        addr_a = 6'd30; data_in_a = 32'hAA_BB_CC_DD; we_a = 1; be_a = 4'b0011; // writes byte0=DD, byte1=CC
        addr_b = 6'd30; data_in_b = 32'h11_22_33_44; we_b = 1; be_b = 4'b1100; // writes byte2=22, byte3=11
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // A writes bytes 0,1 => 0x0000CCDD
        // B writes bytes 2,3 (no conflict with A) => 0x11220000
        // Combined: 0x1122CCDD
        addr_a = 6'd30;
        @(posedge clk); #1;
        check_a(32'h1122CCDD, "Partial collision: no overlap");

        // Overlapping collision: A writes byte 1, B writes bytes 1,2
        // A wins on byte 1, B writes byte 2
        addr_a = 6'd30; data_in_a = 32'h0000FF00; we_a = 1; be_a = 4'b0010; // write byte1=FF
        addr_b = 6'd30; data_in_b = 32'h00009900; we_b = 1; be_b = 4'b0110; // write byte1=99, byte2=00
        @(posedge clk); #1;
        we_a = 0; we_b = 0;
        // Before: 1122CCDD
        // A writes byte1=FF => byte1 becomes FF (A wins over B's byte1=99)
        // B writes byte2=00 (no conflict) => byte2 becomes 00
        // Result: 1100FFDD
        addr_a = 6'd30;
        @(posedge clk); #1;
        check_a(32'h1100FFDD, "Overlap collision: A wins byte1");

        // Read from both ports simultaneously at same address
        addr_a = 6'd0; addr_b = 6'd0;
        we_a = 0; we_b = 0;
        @(posedge clk); #1;
        check_ab(32'hDEADBEEF, 32'hDEADBEEF, "Both read same addr");

        // Write single byte via port B
        addr_b = 6'd40; data_in_b = 32'h000000AB; we_b = 1; be_b = 4'b0001;
        addr_a = 6'd40; we_a = 0;
        @(posedge clk); #1;
        we_b = 0;
        addr_a = 6'd40;
        @(posedge clk); #1;
        check_a(32'h000000AB, "PortB single byte write");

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
