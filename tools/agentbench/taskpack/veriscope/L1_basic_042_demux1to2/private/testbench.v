`timescale 1ns/1ps

module tb_demux1to2;
    reg in;
    reg sel;
    wire out0;
    wire out1;

    // Instantiate the module under test
    demux1to2 uut (

        .in(in),
        .sel(sel),
        .out0(out0),
        .out1(out1)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing demux1to2...");

        // Test 1
        in = 1'b0; sel = 1'b0; #10;
        if ((out0 === 1'b0) && (out1 === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 1'b1; sel = 1'b0; #10;
        if ((out0 === 1'b1) && (out1 === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 1'b0; sel = 1'b1; #10;
        if ((out0 === 1'b0) && (out1 === 1'b0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 1'b1; sel = 1'b1; #10;
        if ((out0 === 1'b0) && (out1 === 1'b1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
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
