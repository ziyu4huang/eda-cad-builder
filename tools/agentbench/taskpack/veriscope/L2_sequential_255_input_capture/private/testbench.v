`timescale 1ns/1ps

module tb_input_capture;

    reg clk, rst, capture_in;
    reg [7:0] data_bus;
    wire [7:0] captured_data;
    wire capture_flag;

    input_capture uut(.clk(clk), .rst(rst), .capture_in(capture_in),
                       .data_bus(data_bus), .captured_data(captured_data),
                       .capture_flag(capture_flag));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_data;
        input exp_flag;
        input [255:0] msg;
        begin
            if (captured_data === exp_data && capture_flag === exp_flag) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data=%h(exp %h) flag=%b(exp %b)",
                         msg, captured_data, exp_data, capture_flag, exp_flag);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Reset ======
        rst = 1; capture_in = 0; data_bus = 8'h00;
        #20;
        rst = 0;

        #10;
        check(8'h00, 1'b0, "all zero after reset");

        // ====== Test 1: No capture when capture_in stays low ======
        data_bus = 8'hAA;
        #10;
        check(8'h00, 1'b0, "no capture: capture_in=0, data unchanged");

        // ====== Test 2: Capture on rising edge of capture_in ======
        data_bus = 8'hAA;
        capture_in = 1;
        // Posedge: capture_in=1, prev=0 -> capture! data<=0xAA, flag<=1
        #10;
        check(8'hAA, 1'b1, "captured 0xAA on rising edge of capture_in");

        // ====== Test 3: No re-capture while capture_in stays high ======
        data_bus = 8'hBB;
        // capture_in still 1, prev now 1 -> no capture
        #10;
        check(8'hAA, 1'b1, "no re-capture: capture_in stays high, data=0xAA");

        data_bus = 8'hCC;
        #10;
        check(8'hAA, 1'b1, "still no capture: data remains 0xAA");

        // ====== Test 4: Deassert capture_in, then re-assert with new data ======
        capture_in = 0;
        data_bus = 8'hDD;
        #10;
        check(8'hAA, 1'b1, "capture_in deasserted: data still 0xAA, flag still 1");

        capture_in = 1;
        data_bus = 8'h55;
        // Rising edge again! capture 0x55
        #10;
        check(8'h55, 1'b1, "captured 0x55 on second rising edge");

        // ====== Test 5: Hold capture_in high, change data ======
        data_bus = 8'h77;
        #10;
        check(8'h55, 1'b1, "no capture: data stays 0x55 (no edge)");

        // ====== Test 6: Reset clears everything ======
        rst = 1;
        #10;
        check(8'h00, 1'b0, "reset clears captured_data and flag");
        rst = 0;
        capture_in = 0;

        #10;
        check(8'h00, 1'b0, "after reset release: still cleared");

        // ====== Test 7: New capture after reset ======
        data_bus = 8'hFF;
        capture_in = 1;
        #10;
        check(8'hFF, 1'b1, "captured 0xFF after reset");

        capture_in = 0;
        data_bus = 8'h00;
        #10;
        check(8'hFF, 1'b1, "data retained: 0xFF, flag still set");

        // ====== Test 8: Rapid toggle of capture_in ======
        // capture_in goes 0->1->0->1
        capture_in = 1;
        data_bus = 8'h11;
        #10;
        // prev was 0 (from above), so this is a rising edge
        check(8'h11, 1'b1, "rapid: captured 0x11 on 0->1");

        capture_in = 0;
        data_bus = 8'h22;
        #10;
        check(8'h11, 1'b1, "rapid: no capture on 1->0");

        capture_in = 1;
        data_bus = 8'h33;
        #10;
        check(8'h33, 1'b1, "rapid: captured 0x33 on 0->1");

        capture_in = 0;
        #10;
        check(8'h33, 1'b1, "rapid: no capture on 1->0, data=0x33");

        #10;

        // Summary
        $display("-----------------------------");
        $display("Pass: %0d, Fail: %0d", pass_count, fail_count);
        if (fail_count == 0)
            $display("TEST PASSED");
        else
            $display("TEST FAILED");

        $finish;
    end

endmodule
