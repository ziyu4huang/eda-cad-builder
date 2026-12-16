`timescale 1ns/1ps

module tb_adder8;
    reg [7:0] a, b;
    reg cin;
    wire [7:0] sum;
    wire cout;

    adder8 uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer i;
    reg [8:0] expected;

    initial begin
        $display("Testing 8-bit Adder...");

        // Test cases
        for (i = 0; i < 50; i = i + 1) begin
            a = $random;
            b = $random;
            cin = $random & 1'b1;

            #10;

            expected = a + b + cin;

            if ({cout, sum} === expected) begin
                pass_count = pass_count + 1;
                $display("[PASS] %d + %d + %d = {%b,%h} (expected %h)",
                         a, b, cin, cout, sum, expected);
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] %d + %d + %d = {%b,%h}, expected %h",
                         a, b, cin, cout, sum, expected);
            end
        end

        // Edge cases
        // Max + Max
        a = 8'hFF; b = 8'hFF; cin = 1; #10;
        expected = 9'h1FF;
        if ({cout, sum} === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Edge: FF + FF + 1 = {%b,%h}", cout, sum);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Edge: FF + FF + 1 = {%b,%h}, expected %h", cout, sum, expected);
        end

        // Zero + Zero
        a = 8'h00; b = 8'h00; cin = 0; #10;
        expected = 9'h000;
        if ({cout, sum} === expected) begin
            pass_count = pass_count + 1;
            $display("[PASS] Edge: 00 + 00 + 0 = {%b,%h}", cout, sum);
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Edge: 00 + 00 + 0 = {%b,%h}, expected %h", cout, sum, expected);
        end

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
