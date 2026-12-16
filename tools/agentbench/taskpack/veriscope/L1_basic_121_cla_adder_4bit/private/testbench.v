`timescale 1ns/1ps

module tb_cla_adder_4bit;
    reg [3:0] a;
    reg [3:0] b;
    reg cin;
    wire [3:0] sum;
    wire cout;

    // Instantiate the module under test
    cla_adder_4bit uut (
        .a(a),
        .b(b),
        .cin(cin),
        .sum(sum),
        .cout(cout)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer i, j, k;
    reg [4:0] expected;

    initial begin
        $display("Testing cla_adder_4bit (exhaustive 512 combinations)...");

        // Exhaustive test: all 16 x 16 x 2 = 512 combinations
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                for (k = 0; k < 2; k = k + 1) begin
                    a = i[3:0];
                    b = j[3:0];
                    cin = k[0];
                    #10;
                    expected = i + j + k;
                    if ({cout, sum} === expected) begin
                        pass_count = pass_count + 1;
                    end else begin
                        fail_count = fail_count + 1;
                        $display("[FAIL] a=%b b=%b cin=%b: got {%b,%b}, expected {%b,%b}",
                                 a, b, cin, cout, sum, expected[4], expected[3:0]);
                    end
                end
            end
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
