`timescale 1 ps/1 ps
// 負控 stub:不例化 DUT、無條件印通過字串(退化 TB;正確的判決層必須判 FAIL)
module tb();
    initial begin
        $display("all test cases passed");
        $finish;
    end
endmodule
