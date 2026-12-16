`timescale 1ns/1ps

module tb_crossbar_4x4;

    reg  [7:0] data_in0, data_in1, data_in2, data_in3;
    reg  [1:0] sel0, sel1, sel2, sel3;
    wire [7:0] data_out0, data_out1, data_out2, data_out3;

    crossbar_4x4 uut (
        .data_in0(data_in0),
        .data_in1(data_in1),
        .data_in2(data_in2),
        .data_in3(data_in3),
        .sel0(sel0),
        .sel1(sel1),
        .sel2(sel2),
        .sel3(sel3),
        .data_out0(data_out0),
        .data_out1(data_out1),
        .data_out2(data_out2),
        .data_out3(data_out3)
    );

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    task check;
        input [7:0] exp_out0, exp_out1, exp_out2, exp_out3;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            #10;
            if (data_out0 === exp_out0 && data_out1 === exp_out1 &&
                data_out2 === exp_out2 && data_out3 === exp_out3) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s", test_num, test_desc);
                $display("  out0=%h(exp %h) out1=%h(exp %h) out2=%h(exp %h) out3=%h(exp %h)",
                         data_out0, exp_out0, data_out1, exp_out1,
                         data_out2, exp_out2, data_out3, exp_out3);
            end
        end
    endtask

    initial begin
        $display("Testing 4x4 Crossbar Switch...");

        // Set fixed input data
        data_in0 = 8'hAA;
        data_in1 = 8'hBB;
        data_in2 = 8'hCC;
        data_in3 = 8'hDD;

        // All selects to input 0
        sel0 = 2'b00; sel1 = 2'b00; sel2 = 2'b00; sel3 = 2'b00;
        check(8'hAA, 8'hAA, 8'hAA, 8'hAA, "all sel=0");

        // All selects to input 1
        sel0 = 2'b01; sel1 = 2'b01; sel2 = 2'b01; sel3 = 2'b01;
        check(8'hBB, 8'hBB, 8'hBB, 8'hBB, "all sel=1");

        // All selects to input 2
        sel0 = 2'b10; sel1 = 2'b10; sel2 = 2'b10; sel3 = 2'b10;
        check(8'hCC, 8'hCC, 8'hCC, 8'hCC, "all sel=2");

        // All selects to input 3
        sel0 = 2'b11; sel1 = 2'b11; sel2 = 2'b11; sel3 = 2'b11;
        check(8'hDD, 8'hDD, 8'hDD, 8'hDD, "all sel=3");

        // Identity mapping: out0<-in0, out1<-in1, out2<-in2, out3<-in3
        sel0 = 2'b00; sel1 = 2'b01; sel2 = 2'b10; sel3 = 2'b11;
        check(8'hAA, 8'hBB, 8'hCC, 8'hDD, "identity mapping");

        // Reverse mapping: out0<-in3, out1<-in2, out2<-in1, out3<-in0
        sel0 = 2'b11; sel1 = 2'b10; sel2 = 2'b01; sel3 = 2'b00;
        check(8'hDD, 8'hCC, 8'hBB, 8'hAA, "reverse mapping");

        // Rotate mapping: out0<-in1, out1<-in2, out2<-in3, out3<-in0
        sel0 = 2'b01; sel1 = 2'b10; sel2 = 2'b11; sel3 = 2'b00;
        check(8'hBB, 8'hCC, 8'hDD, 8'hAA, "rotate mapping");

        // Mixed: out0<-in2, out1<-in0, out2<-in3, out3<-in1
        sel0 = 2'b10; sel1 = 2'b00; sel2 = 2'b11; sel3 = 2'b01;
        check(8'hCC, 8'hAA, 8'hDD, 8'hBB, "mixed mapping");

        // Change data values
        data_in0 = 8'h11;
        data_in1 = 8'h22;
        data_in2 = 8'h33;
        data_in3 = 8'h44;

        sel0 = 2'b00; sel1 = 2'b01; sel2 = 2'b10; sel3 = 2'b11;
        check(8'h11, 8'h22, 8'h33, 8'h44, "new data identity");

        sel0 = 2'b11; sel1 = 2'b00; sel2 = 2'b01; sel3 = 2'b10;
        check(8'h44, 8'h11, 8'h22, 8'h33, "new data rotate");

        // Fan-out: all outputs from in2
        sel0 = 2'b10; sel1 = 2'b10; sel2 = 2'b10; sel3 = 2'b10;
        check(8'h33, 8'h33, 8'h33, 8'h33, "fan-out from in2");

        // Boundary values
        data_in0 = 8'h00;
        data_in1 = 8'hFF;
        data_in2 = 8'h55;
        data_in3 = 8'hA5;

        sel0 = 2'b01; sel1 = 2'b11; sel2 = 2'b00; sel3 = 2'b10;
        check(8'hFF, 8'hA5, 8'h00, 8'h55, "boundary values mixed");

        sel0 = 2'b00; sel1 = 2'b00; sel2 = 2'b01; sel3 = 2'b01;
        check(8'h00, 8'h00, 8'hFF, 8'hFF, "pairs sel");

        sel0 = 2'b10; sel1 = 2'b11; sel2 = 2'b10; sel3 = 2'b11;
        check(8'h55, 8'hA5, 8'h55, 8'hA5, "alternating pairs");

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
