`timescale 1ns/1ps

module tb_priority_enc_32;

    reg  [31:0] req;
    wire [4:0]  enc;
    wire        valid;

    priority_enc_32 uut (
        .req(req), .enc(enc), .valid(valid)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num   = 0;

    task check;
        input [31:0] treq;
        input [4:0]  exp_enc;
        input        exp_valid;
        begin
            test_num = test_num + 1;
            req = treq;
            #10;
            if (enc !== exp_enc || valid !== exp_valid) begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: req=%h | enc=%0d (exp %0d) valid=%b (exp %b)",
                         test_num, treq, enc, exp_enc, valid, exp_valid);
            end else begin
                pass_count = pass_count + 1;
            end
        end
    endtask

    initial begin
        $display("Testing Priority Encoder (32-input)...");

        // All zeros - no valid
        check(32'h00000000, 5'd0, 1'b0);

        // Single bit set at each position
        check(32'h00000001, 5'd0,  1'b1); // bit 0
        check(32'h00000002, 5'd1,  1'b1); // bit 1
        check(32'h00000004, 5'd2,  1'b1); // bit 2
        check(32'h00000008, 5'd3,  1'b1); // bit 3
        check(32'h00000010, 5'd4,  1'b1); // bit 4
        check(32'h00000020, 5'd5,  1'b1); // bit 5
        check(32'h00000080, 5'd7,  1'b1); // bit 7
        check(32'h00000100, 5'd8,  1'b1); // bit 8
        check(32'h00001000, 5'd12, 1'b1); // bit 12
        check(32'h00010000, 5'd16, 1'b1); // bit 16
        check(32'h00100000, 5'd20, 1'b1); // bit 20
        check(32'h01000000, 5'd24, 1'b1); // bit 24
        check(32'h10000000, 5'd28, 1'b1); // bit 28
        check(32'h40000000, 5'd30, 1'b1); // bit 30
        check(32'h80000000, 5'd31, 1'b1); // bit 31

        // Multiple bits - highest priority wins
        check(32'h00000003, 5'd1,  1'b1); // bits 0,1 -> 1
        check(32'h0000000F, 5'd3,  1'b1); // bits 0-3 -> 3
        check(32'h000000FF, 5'd7,  1'b1); // bits 0-7 -> 7
        check(32'h0000FFFF, 5'd15, 1'b1); // bits 0-15 -> 15
        check(32'hFFFFFFFF, 5'd31, 1'b1); // all bits -> 31

        // MSB set with other bits
        check(32'h80000001, 5'd31, 1'b1); // bit 31 and 0
        check(32'hC0000000, 5'd31, 1'b1); // bits 31 and 30
        check(32'h80001234, 5'd31, 1'b1); // bit 31 with scattered

        // Various patterns
        check(32'h00008001, 5'd15, 1'b1); // bit 15 and 0
        check(32'h00005555, 5'd14, 1'b1); // alternating in lower half
        check(32'hAAAAAAAA, 5'd31, 1'b1); // even bits set
        check(32'h55555555, 5'd30, 1'b1); // odd bits set
        check(32'h00000080, 5'd7,  1'b1); // isolated bit 7
        check(32'h00800000, 5'd23, 1'b1); // isolated bit 23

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
