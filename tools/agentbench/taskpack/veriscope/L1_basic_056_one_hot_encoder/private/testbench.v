`timescale 1ns/1ps

module tb_one_hot_encoder;
    reg [2:0] bin;
    wire [7:0] onehot;

    // Instantiate the module under test
    one_hot_encoder uut (

        .bin(bin),
        .onehot(onehot)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing one_hot_encoder...");

        // Test 1
        bin = 3'h0; #10;
        if ((onehot === 8'h1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        bin = 3'h1; #10;
        if ((onehot === 8'h2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        bin = 3'h2; #10;
        if ((onehot === 8'h4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        bin = 3'h3; #10;
        if ((onehot === 8'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        bin = 3'h4; #10;
        if ((onehot === 8'h10)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        bin = 3'h5; #10;
        if ((onehot === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        bin = 3'h6; #10;
        if ((onehot === 8'h40)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        bin = 3'h7; #10;
        if ((onehot === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end

        // Summary
        $display("");
        $display("=================================");
        $display("PASS: %0d", pass_count);
        $display("FAIL: %0d", fail_count);

        if (fail_count == 0) begin
            $display("TEST PASSED");
        end else begin
            $display("TEST FAILED");
        end
        $display("=================================");

        $finish;
    end
endmodule
