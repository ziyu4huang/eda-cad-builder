`timescale 1ns/1ps

module tb_byte_select;
    reg [31:0] in;
    reg [1:0] sel;
    wire [7:0] y;

    // Instantiate the module under test
    byte_select uut (

        .in(in),
        .sel(sel),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing byte_select...");

        // Test 1
        in = 32'h0; sel = 2'h0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in = 32'h2b85ba4; sel = 2'h2; #10;
        if ((y === 8'hb8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in = 32'h8ed5ce0; sel = 2'h3; #10;
        if ((y === 8'h8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in = 32'h980a86b; sel = 2'h3; #10;
        if ((y === 8'h9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in = 32'hff631e7; sel = 2'h0; #10;
        if ((y === 8'he7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in = 32'h11ed0b3a; sel = 2'h2; #10;
        if ((y === 8'hed)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in = 32'h18795c98; sel = 2'h1; #10;
        if ((y === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in = 32'h1c55481e; sel = 2'h1; #10;
        if ((y === 8'h48)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in = 32'h21ad959d; sel = 2'h3; #10;
        if ((y === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in = 32'h23744a7b; sel = 2'h2; #10;
        if ((y === 8'h74)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in = 32'h2980f876; sel = 2'h3; #10;
        if ((y === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in = 32'h3158d757; sel = 2'h1; #10;
        if ((y === 8'hd7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in = 32'h3bfbb61d; sel = 2'h1; #10;
        if ((y === 8'hb6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in = 32'h40ace251; sel = 2'h0; #10;
        if ((y === 8'h51)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in = 32'h41290780; sel = 2'h2; #10;
        if ((y === 8'h29)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in = 32'h4adea6f1; sel = 2'h3; #10;
        if ((y === 8'h4a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in = 32'h4baaf594; sel = 2'h1; #10;
        if ((y === 8'hf5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in = 32'h4dc0a004; sel = 2'h1; #10;
        if ((y === 8'ha0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in = 32'h53519b29; sel = 2'h2; #10;
        if ((y === 8'h51)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in = 32'h5b5e187b; sel = 2'h2; #10;
        if ((y === 8'h5e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in = 32'h6be213ee; sel = 2'h3; #10;
        if ((y === 8'h6b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in = 32'h6e0c46e3; sel = 2'h3; #10;
        if ((y === 8'h6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in = 32'h6e5a7901; sel = 2'h3; #10;
        if ((y === 8'h6e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in = 32'h72f5cde4; sel = 2'h1; #10;
        if ((y === 8'hcd)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in = 32'h74957191; sel = 2'h1; #10;
        if ((y === 8'h71)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in = 32'h7639a896; sel = 2'h2; #10;
        if ((y === 8'h39)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in = 32'h831e6d34; sel = 2'h0; #10;
        if ((y === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in = 32'h8323c39e; sel = 2'h3; #10;
        if ((y === 8'h83)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in = 32'h8b3dbe80; sel = 2'h3; #10;
        if ((y === 8'h8b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in = 32'h97e02d77; sel = 2'h1; #10;
        if ((y === 8'h2d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in = 32'h9e01cfe5; sel = 2'h0; #10;
        if ((y === 8'he5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in = 32'h9f344e1f; sel = 2'h2; #10;
        if ((y === 8'h34)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in = 32'ha58afd28; sel = 2'h3; #10;
        if ((y === 8'ha5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in = 32'ha8b85117; sel = 2'h3; #10;
        if ((y === 8'ha8)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in = 32'ha92178a7; sel = 2'h2; #10;
        if ((y === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in = 32'ha9c426cd; sel = 2'h1; #10;
        if ((y === 8'h26)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in = 32'had6746a2; sel = 2'h1; #10;
        if ((y === 8'h46)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in = 32'hae928a95; sel = 2'h2; #10;
        if ((y === 8'h92)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in = 32'haec3e572; sel = 2'h0; #10;
        if ((y === 8'h72)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in = 32'hb3f78c83; sel = 2'h1; #10;
        if ((y === 8'h8c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in = 32'hb7fe77d1; sel = 2'h0; #10;
        if ((y === 8'hd1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in = 32'hc51e1c3e; sel = 2'h1; #10;
        if ((y === 8'h1c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in = 32'hd603ac81; sel = 2'h2; #10;
        if ((y === 8'h3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in = 32'hdfb739b2; sel = 2'h2; #10;
        if ((y === 8'hb7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in = 32'hdff52b96; sel = 2'h3; #10;
        if ((y === 8'hdf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in = 32'he9d759fe; sel = 2'h3; #10;
        if ((y === 8'he9)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in = 32'hec1aac2c; sel = 2'h0; #10;
        if ((y === 8'h2c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in = 32'hec95cef5; sel = 2'h0; #10;
        if ((y === 8'hf5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in = 32'hefbb1f8d; sel = 2'h2; #10;
        if ((y === 8'hbb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in = 32'hf7ee20ef; sel = 2'h0; #10;
        if ((y === 8'hef)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in = 32'hff615ac6; sel = 2'h1; #10;
        if ((y === 8'h5a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        in = 32'hffffffff; sel = 2'h3; #10;
        if ((y === 8'hff)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 52");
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
