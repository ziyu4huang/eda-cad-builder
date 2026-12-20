module tb_register_file_8x8;
    reg clk, we;
    reg [2:0] wa, ra1, ra2;
    reg [7:0] wd;
    wire [7:0] rd1, rd2;
    register_file_8x8 uut(.clk(clk), .we(we), .wa(wa), .wd(wd),
                           .ra1(ra1), .ra2(ra2), .rd1(rd1), .rd2(rd2));
    initial clk = 0;
    always #5 clk = ~clk;
    integer pass = 0, fail = 0;
    initial begin
        we = 1; wa = 3'd0; wd = 8'hAA; #10;
        wa = 3'd1; wd = 8'h55; #10;
        we = 0; ra1 = 3'd0; ra2 = 3'd1; #10;
        if (rd1 === 8'hAA && rd2 === 8'h55) pass++; else fail++;
        if (fail == 0) $display("TEST PASSED"); else $display("TEST FAILED");
        $finish;
    end
endmodule
