// mac16 self-checking TB — 驗證 XLS codegen 產出的組合邏輯模組。
// 黃金值在 TB 內計算:(a*b+c) mod 2^16(與 tests/xls/spec/mac.x 的 DSLX 語意一致)。
`timescale 1ns/1ps
module mac16_tb;
  reg  [15:0] a, b, c;
  wire [15:0] out;
  integer     i, errors;
  reg [15:0]  exp;

  mac16 dut(.a(a), .b(b), .c(c), .out(out));

  task check(input [15:0] ta, tb_, tc);
    begin
      a = ta; b = tb_; c = tc;
      #1;
      exp = (ta * tb_ + tc) & 16'hFFFF;
      if (out !== exp) begin
        $display("FAIL: a=%h b=%h c=%h out=%h exp=%h", a, b, c, out, exp);
        errors = errors + 1;
      end
    end
  endtask

  initial begin
    errors = 0;
    check(16'h0000, 16'h0005, 16'h0007);
    check(16'h0002, 16'h0003, 16'h0004);
    check(16'hFFFF, 16'hFFFF, 16'h0000);  // wrap:(FFFF*FFFF) mod 2^16 = 1
    check(16'hFFFF, 16'h0002, 16'h0001);
    check(16'h8000, 16'h0002, 16'h0000);  // 0x10000 wrap → 0
    check(16'h1234, 16'h5678, 16'h9ABC);
    for (i = 0; i < 32; i = i + 1)
      check($random, $random, $random);
    if (errors == 0) $display("MAC16_TB_ALL_PASS");
    else $display("MAC16_TB_FAIL count=%0d", errors);
    $finish(errors == 0 ? 0 : 1);
  end
endmodule
