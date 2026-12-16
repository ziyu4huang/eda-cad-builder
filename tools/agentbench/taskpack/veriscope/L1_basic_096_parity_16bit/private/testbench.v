`timescale 1ns/1ps
module tb_parity;
    reg [15:0] data;
    wire even_parity, odd_parity;
    parity_16bit dut(.data(data), .even_parity(even_parity), .odd_parity(odd_parity));
    integer i, pass_count, fail_count, cnt;
    initial begin
        pass_count = 0; fail_count = 0;
        for (i = 0; i < 100; i = i + 1) begin
            data = $random; #10;
            if (even_parity !== ^data || odd_parity !== ~(^data)) fail_count = fail_count + 1;
            else pass_count = pass_count + 1;
        end
        if (fail_count == 0) $display("TEST PASSED");
        else $display("TEST FAILED: %0d errors", fail_count);
        $finish;
    end
endmodule
