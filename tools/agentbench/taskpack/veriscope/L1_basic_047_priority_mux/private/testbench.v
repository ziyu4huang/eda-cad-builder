`timescale 1ns/1ps

module tb_priority_mux;
    reg [7:0] in0;
    reg [7:0] in1;
    reg [7:0] in2;
    reg [7:0] in3;
    reg [3:0] valid;
    wire [7:0] y;

    // Instantiate the module under test
    priority_mux uut (

        .in0(in0),
        .in1(in1),
        .in2(in2),
        .in3(in3),
        .valid(valid),
        .y(y)
    );

    integer pass_count = 0;
    integer fail_count = 0;

    initial begin
        $display("Testing priority_mux...");

        // Test 1
        in0 = 8'h0; in1 = 8'h0; in2 = 8'h0; in3 = 8'h0; valid = 4'h0; #10;
        if ((y === 8'h0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 1");
        end
        // Test 2
        in0 = 8'h1d; in1 = 8'h98; in2 = 8'hf; in3 = 8'he2; valid = 4'hd; #10;
        if ((y === 8'he2)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 2");
        end
        // Test 3
        in0 = 8'h20; in1 = 8'h5c; in2 = 8'hfc; in3 = 8'h62; valid = 4'h1; #10;
        if ((y === 8'h20)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 3");
        end
        // Test 4
        in0 = 8'h20; in1 = 8'h8e; in2 = 8'h80; in3 = 8'h16; valid = 4'h5; #10;
        if ((y === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 4");
        end
        // Test 5
        in0 = 8'h23; in1 = 8'h58; in2 = 8'h21; in3 = 8'hf9; valid = 4'h6; #10;
        if ((y === 8'h21)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 5");
        end
        // Test 6
        in0 = 8'h2b; in1 = 8'h1e; in2 = 8'ha8; in3 = 8'h2e; valid = 4'h8; #10;
        if ((y === 8'h2e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 6");
        end
        // Test 7
        in0 = 8'h2d; in1 = 8'he7; in2 = 8'h9c; in3 = 8'h38; valid = 4'h4; #10;
        if ((y === 8'h9c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 7");
        end
        // Test 8
        in0 = 8'h2e; in1 = 8'hf9; in2 = 8'h7; in3 = 8'h49; valid = 4'h5; #10;
        if ((y === 8'h7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 8");
        end
        // Test 9
        in0 = 8'h3f; in1 = 8'h39; in2 = 8'ha4; in3 = 8'hd; valid = 4'h7; #10;
        if ((y === 8'ha4)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 9");
        end
        // Test 10
        in0 = 8'h44; in1 = 8'h99; in2 = 8'h3b; in3 = 8'hef; valid = 4'h3; #10;
        if ((y === 8'h99)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 10");
        end
        // Test 11
        in0 = 8'h48; in1 = 8'h99; in2 = 8'h5a; in3 = 8'he8; valid = 4'h6; #10;
        if ((y === 8'h5a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 11");
        end
        // Test 12
        in0 = 8'h4e; in1 = 8'h52; in2 = 8'hb9; in3 = 8'hfa; valid = 4'h2; #10;
        if ((y === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 12");
        end
        // Test 13
        in0 = 8'h54; in1 = 8'h1c; in2 = 8'h94; in3 = 8'h5; valid = 4'he; #10;
        if ((y === 8'h5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 13");
        end
        // Test 14
        in0 = 8'h60; in1 = 8'h57; in2 = 8'hc; in3 = 8'h52; valid = 4'ha; #10;
        if ((y === 8'h52)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 14");
        end
        // Test 15
        in0 = 8'h60; in1 = 8'he8; in2 = 8'h14; in3 = 8'h50; valid = 4'h8; #10;
        if ((y === 8'h50)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 15");
        end
        // Test 16
        in0 = 8'h63; in1 = 8'h45; in2 = 8'h26; in3 = 8'h75; valid = 4'h2; #10;
        if ((y === 8'h45)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 16");
        end
        // Test 17
        in0 = 8'h63; in1 = 8'h5e; in2 = 8'hcc; in3 = 8'h31; valid = 4'hb; #10;
        if ((y === 8'h31)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 17");
        end
        // Test 18
        in0 = 8'h6b; in1 = 8'h2d; in2 = 8'h3; in3 = 8'h3b; valid = 4'ha; #10;
        if ((y === 8'h3b)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 18");
        end
        // Test 19
        in0 = 8'h6e; in1 = 8'h82; in2 = 8'hcb; in3 = 8'h7a; valid = 4'h6; #10;
        if ((y === 8'hcb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 19");
        end
        // Test 20
        in0 = 8'h72; in1 = 8'hda; in2 = 8'h9; in3 = 8'h6d; valid = 4'hc; #10;
        if ((y === 8'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 20");
        end
        // Test 21
        in0 = 8'h78; in1 = 8'h34; in2 = 8'h4e; in3 = 8'h4; valid = 4'h1; #10;
        if ((y === 8'h78)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 21");
        end
        // Test 22
        in0 = 8'h7b; in1 = 8'he1; in2 = 8'he7; in3 = 8'h23; valid = 4'h3; #10;
        if ((y === 8'he1)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 22");
        end
        // Test 23
        in0 = 8'h7e; in1 = 8'h36; in2 = 8'h9; in3 = 8'h43; valid = 4'ha; #10;
        if ((y === 8'h43)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 23");
        end
        // Test 24
        in0 = 8'h8f; in1 = 8'h7e; in2 = 8'hdf; in3 = 8'h42; valid = 4'h8; #10;
        if ((y === 8'h42)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 24");
        end
        // Test 25
        in0 = 8'h94; in1 = 8'h37; in2 = 8'hd5; in3 = 8'hdd; valid = 4'h0; #10;
        if ((y === 8'h94)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 25");
        end
        // Test 26
        in0 = 8'h99; in1 = 8'h4d; in2 = 8'hf3; in3 = 8'hcf; valid = 4'hf; #10;
        if ((y === 8'hcf)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 26");
        end
        // Test 27
        in0 = 8'h9e; in1 = 8'h4; in2 = 8'hfc; in3 = 8'ha3; valid = 4'h6; #10;
        if ((y === 8'hfc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 27");
        end
        // Test 28
        in0 = 8'h9e; in1 = 8'h6c; in2 = 8'h3a; in3 = 8'h1a; valid = 4'h7; #10;
        if ((y === 8'h3a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 28");
        end
        // Test 29
        in0 = 8'ha5; in1 = 8'h94; in2 = 8'hca; in3 = 8'h5e; valid = 4'hb; #10;
        if ((y === 8'h5e)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 29");
        end
        // Test 30
        in0 = 8'hab; in1 = 8'h25; in2 = 8'h5c; in3 = 8'ha6; valid = 4'h4; #10;
        if ((y === 8'h5c)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 30");
        end
        // Test 31
        in0 = 8'hac; in1 = 8'h6; in2 = 8'hb7; in3 = 8'h7; valid = 4'h5; #10;
        if ((y === 8'hb7)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 31");
        end
        // Test 32
        in0 = 8'hac; in1 = 8'hd3; in2 = 8'hdc; in3 = 8'h8f; valid = 4'h7; #10;
        if ((y === 8'hdc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 32");
        end
        // Test 33
        in0 = 8'had; in1 = 8'hbc; in2 = 8'hfb; in3 = 8'hfa; valid = 4'h4; #10;
        if ((y === 8'hfb)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 33");
        end
        // Test 34
        in0 = 8'haf; in1 = 8'h8e; in2 = 8'he; in3 = 8'h23; valid = 4'h4; #10;
        if ((y === 8'he)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 34");
        end
        // Test 35
        in0 = 8'hb2; in1 = 8'hc2; in2 = 8'hec; in3 = 8'h41; valid = 4'hc; #10;
        if ((y === 8'h41)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 35");
        end
        // Test 36
        in0 = 8'hb5; in1 = 8'h88; in2 = 8'h9f; in3 = 8'h62; valid = 4'h0; #10;
        if ((y === 8'hb5)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 36");
        end
        // Test 37
        in0 = 8'hb6; in1 = 8'h78; in2 = 8'h66; in3 = 8'h5f; valid = 4'h0; #10;
        if ((y === 8'hb6)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 37");
        end
        // Test 38
        in0 = 8'hc0; in1 = 8'h6a; in2 = 8'ha1; in3 = 8'ha3; valid = 4'h3; #10;
        if ((y === 8'h6a)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 38");
        end
        // Test 39
        in0 = 8'hcb; in1 = 8'h4f; in2 = 8'h8a; in3 = 8'h7a; valid = 4'h2; #10;
        if ((y === 8'h4f)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 39");
        end
        // Test 40
        in0 = 8'hd3; in1 = 8'h7c; in2 = 8'h56; in3 = 8'h10; valid = 4'h0; #10;
        if ((y === 8'hd3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 40");
        end
        // Test 41
        in0 = 8'hd3; in1 = 8'he5; in2 = 8'h3d; in3 = 8'h80; valid = 4'hd; #10;
        if ((y === 8'h80)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 41");
        end
        // Test 42
        in0 = 8'hda; in1 = 8'hdd; in2 = 8'hae; in3 = 8'h1d; valid = 4'hd; #10;
        if ((y === 8'h1d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 42");
        end
        // Test 43
        in0 = 8'hde; in1 = 8'h3c; in2 = 8'h50; in3 = 8'hfc; valid = 4'h4; #10;
        if ((y === 8'h50)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 43");
        end
        // Test 44
        in0 = 8'he3; in1 = 8'h67; in2 = 8'h17; in3 = 8'h63; valid = 4'h0; #10;
        if ((y === 8'he3)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 44");
        end
        // Test 45
        in0 = 8'he7; in1 = 8'h73; in2 = 8'h3d; in3 = 8'h56; valid = 4'hb; #10;
        if ((y === 8'h56)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 45");
        end
        // Test 46
        in0 = 8'he9; in1 = 8'hc4; in2 = 8'ha3; in3 = 8'h6d; valid = 4'hb; #10;
        if ((y === 8'h6d)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 46");
        end
        // Test 47
        in0 = 8'hef; in1 = 8'h37; in2 = 8'h29; in3 = 8'h76; valid = 4'h3; #10;
        if ((y === 8'h37)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 47");
        end
        // Test 48
        in0 = 8'hf0; in1 = 8'hde; in2 = 8'hec; in3 = 8'h1f; valid = 4'h0; #10;
        if ((y === 8'hf0)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 48");
        end
        // Test 49
        in0 = 8'hf2; in1 = 8'ha5; in2 = 8'h51; in3 = 8'h92; valid = 4'h4; #10;
        if ((y === 8'h51)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 49");
        end
        // Test 50
        in0 = 8'hf7; in1 = 8'hdc; in2 = 8'h4b; in3 = 8'h90; valid = 4'h2; #10;
        if ((y === 8'hdc)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 50");
        end
        // Test 51
        in0 = 8'hf8; in1 = 8'h9d; in2 = 8'hcb; in3 = 8'h90; valid = 4'hc; #10;
        if ((y === 8'h90)) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test 51");
        end
        // Test 52
        in0 = 8'hff; in1 = 8'hff; in2 = 8'hff; in3 = 8'hff; valid = 4'hf; #10;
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
