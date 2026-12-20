`timescale 1ns/1ps

module tb_double_buffer;

    reg clk, rst;
    reg [7:0] data_in;
    reg write_en, swap;
    wire [7:0] data_out;

    double_buffer uut(.clk(clk), .rst(rst), .data_in(data_in),
                      .write_en(write_en), .swap(swap), .data_out(data_out));

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;

    task check;
        input [7:0] exp_data;
        input [255:0] msg;
        begin
            if (data_out === exp_data) begin
                $display("[PASS] %0s", msg);
                pass_count = pass_count + 1;
            end else begin
                $display("[FAIL] %0s: data_out=%0d, expected %0d", msg, data_out, exp_data);
                fail_count = fail_count + 1;
            end
        end
    endtask

    initial begin
        // ====== Test 1: Reset ======
        rst = 1; write_en = 0; swap = 0; data_in = 8'd0;
        #20;
        rst = 0;
        #10;
        check(8'd0, "After reset: data_out=0 (front=0)");

        // ====== Test 2: Write to back buffer, front unchanged ======
        write_en = 1; data_in = 8'd100;
        #10;
        write_en = 0;
        check(8'd0, "Write 100 to back: data_out=0 (front unchanged)");

        // ====== Test 3: Verify front still holds after another cycle ======
        #10;
        check(8'd0, "Front still 0 after idle cycle");

        // ====== Test 4: Swap - front gets back value ======
        swap = 1;
        #10;
        swap = 0;
        check(8'd100, "After swap: data_out=100 (front=old back)");

        // ====== Test 5: Back now holds old front value (0) ======
        // Swap again to verify back had the old front value
        swap = 1;
        #10;
        swap = 0;
        check(8'd0, "Swap back: data_out=0 (front=old back which was 0)");

        // ====== Test 6: Write new value and swap ======
        write_en = 1; data_in = 8'd55;
        #10;
        write_en = 0;
        check(8'd0, "Write 55 to back: data_out=0 (front unchanged)");

        swap = 1;
        #10;
        swap = 0;
        check(8'd55, "Swap: data_out=55");

        // ====== Test 7: Write 200 to back, verify front=55 holds ======
        write_en = 1; data_in = 8'd200;
        #10;
        write_en = 0;
        check(8'd55, "Write 200 to back: front still 55");

        // ====== Test 8: Swap again ======
        swap = 1;
        #10;
        swap = 0;
        check(8'd200, "Swap: data_out=200");

        // ====== Test 9: swap takes priority over write_en ======
        // Currently front=200, back=55
        write_en = 1; swap = 1; data_in = 8'd99;
        #10;
        write_en = 0; swap = 0;
        check(8'd55, "swap+write_en simultaneous: swap wins, data_out=55 (old back)");

        // Verify back got old front (200), not data_in (99)
        swap = 1;
        #10;
        swap = 0;
        check(8'd200, "Verify back had old front=200 (write ignored during swap)");

        // ====== Test 10: Reset mid-operation ======
        write_en = 1; data_in = 8'd150;
        #10;
        write_en = 0;
        // back=150, front=200
        rst = 1;
        #10;
        rst = 0;
        check(8'd0, "Reset mid-operation: data_out=0");

        // Verify back also cleared by swapping
        swap = 1;
        #10;
        swap = 0;
        check(8'd0, "After reset swap: data_out=0 (back was also 0)");

        // ====== Test 11: Write max value ======
        write_en = 1; data_in = 8'd255;
        #10;
        write_en = 0;
        check(8'd0, "Write 255 to back: front still 0");

        swap = 1;
        #10;
        swap = 0;
        check(8'd255, "Swap: data_out=255 (max value)");

        // ====== Test 12: Multiple writes before swap ======
        write_en = 1; data_in = 8'd10;
        #10;
        data_in = 8'd20;
        #10;
        data_in = 8'd30;
        #10;
        write_en = 0;
        check(8'd255, "Multiple writes to back: front still 255");

        swap = 1;
        #10;
        swap = 0;
        check(8'd30, "Swap after multiple writes: data_out=30 (last written)");

        // ====== Test 13: Write with write_en=0 should not change back ======
        write_en = 0; data_in = 8'd99;
        #10;
        swap = 1;
        #10;
        swap = 0;
        check(8'd255, "write_en=0 ignored: swap shows back=255 (old front, unchanged)");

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
