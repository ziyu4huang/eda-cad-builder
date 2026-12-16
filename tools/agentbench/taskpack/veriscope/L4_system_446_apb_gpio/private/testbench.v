`timescale 1ns/1ps

module tb_apb_gpio;

    reg clk, rst;
    reg [3:0] paddr;
    reg [7:0] pwdata;
    reg pwrite, psel, penable;
    wire [7:0] prdata;
    wire pready;
    reg [7:0] gpio_in;
    wire [7:0] gpio_out;
    wire [7:0] gpio_oe;
    wire gpio_irq;

    apb_gpio uut (
        .clk(clk), .rst(rst),
        .paddr(paddr), .pwdata(pwdata), .pwrite(pwrite),
        .psel(psel), .penable(penable),
        .prdata(prdata), .pready(pready),
        .gpio_in(gpio_in),
        .gpio_out(gpio_out), .gpio_oe(gpio_oe), .gpio_irq(gpio_irq)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    integer pass_count = 0;
    integer fail_count = 0;
    integer test_num = 0;

    // APB write task: setup phase + access phase
    task apb_write;
        input [3:0] addr;
        input [7:0] data;
        begin
            // Setup phase
            @(posedge clk); #1;
            psel = 1; pwrite = 1; paddr = addr; pwdata = data; penable = 0;
            // Access phase
            @(posedge clk); #1;
            penable = 1;
            @(posedge clk); #1;
            psel = 0; penable = 0; pwrite = 0;
        end
    endtask

    // APB read task: setup phase + access phase
    task apb_read;
        input [3:0] addr;
        begin
            // Setup phase
            @(posedge clk); #1;
            psel = 1; pwrite = 0; paddr = addr; penable = 0;
            // Access phase
            @(posedge clk); #1;
            penable = 1;
            @(posedge clk); #1;
            psel = 0; penable = 0;
        end
    endtask

    task check_val;
        input [7:0] expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (prdata === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - prdata=0x%02h (exp 0x%02h)",
                         test_num, test_desc, prdata, expected);
            end
        end
    endtask

    task check_signal;
        input actual;
        input expected;
        input [255:0] test_desc;
        begin
            test_num = test_num + 1;
            if (actual === expected) begin
                pass_count = pass_count + 1;
            end else begin
                fail_count = fail_count + 1;
                $display("[FAIL] Test %0d: %0s - got %b (exp %b)",
                         test_num, test_desc, actual, expected);
            end
        end
    endtask

    initial begin
        $display("Testing APB GPIO Controller...");

        // Initialize
        rst = 1;
        psel = 0; penable = 0; pwrite = 0;
        paddr = 0; pwdata = 0;
        gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;

        // Check reset state
        check_signal(gpio_irq, 1'b0, "Reset: no IRQ");
        test_num = test_num + 1;
        if (gpio_out === 8'h00 && gpio_oe === 8'h00) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset state - gpio_out=0x%02h, gpio_oe=0x%02h",
                     test_num, gpio_out, gpio_oe);
        end

        rst = 0;
        @(posedge clk); #1;

        // Test 1: Write to DATA register (0x0)
        apb_write(4'h0, 8'hA5);
        test_num = test_num + 1;
        if (gpio_out === 8'hA5) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Write DATA - gpio_out=0x%02h (exp 0xA5)", test_num, gpio_out);
        end

        // Test 2: Read DATA register returns gpio_in
        gpio_in = 8'h3C;
        @(posedge clk); #1;
        apb_read(4'h0);
        check_val(8'h3C, "Read DATA returns gpio_in");

        // Test 3: Write to DIR register (0x4)
        apb_write(4'h4, 8'hFF);
        test_num = test_num + 1;
        if (gpio_oe === 8'hFF) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Write DIR - gpio_oe=0x%02h (exp 0xFF)", test_num, gpio_oe);
        end

        // Test 4: Read DIR register
        apb_read(4'h4);
        check_val(8'hFF, "Read DIR");

        // Test 5: Write partial DIR
        apb_write(4'h4, 8'h0F);
        test_num = test_num + 1;
        if (gpio_oe === 8'h0F) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Write DIR partial - gpio_oe=0x%02h (exp 0x0F)", test_num, gpio_oe);
        end

        // Test 6: Write INT_EN register (0x8)
        apb_write(4'h8, 8'h03);
        apb_read(4'h8);
        check_val(8'h03, "Read INT_EN");

        // Test 7: Trigger interrupt by rising edge on gpio_in bit 0
        gpio_in = 8'h00;
        @(posedge clk); #1; // register prev
        @(posedge clk); #1; // ensure stable prev
        gpio_in = 8'h01; // rising edge on bit 0
        @(posedge clk); #1; // detect rising edge
        @(posedge clk); #1; // allow propagation
        check_signal(gpio_irq, 1'b1, "IRQ asserted on gpio_in[0] rising edge");

        // Test 8: Read INT_STAT
        apb_read(4'hC);
        check_val(8'h01, "INT_STAT shows bit 0");

        // Test 9: Clear interrupt by writing 1 to INT_STAT
        apb_write(4'hC, 8'h01);
        @(posedge clk); #1;
        check_signal(gpio_irq, 1'b0, "IRQ cleared after W1C");

        // Test 10: Verify INT_STAT is cleared
        apb_read(4'hC);
        check_val(8'h00, "INT_STAT cleared");

        // Test 11: Edge on disabled pin should not trigger IRQ
        gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        gpio_in = 8'h04; // bit 2 rising, but INT_EN only has bits 0,1
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal(gpio_irq, 1'b0, "No IRQ for disabled pin");

        // Test 12: Multiple interrupts
        apb_write(4'h8, 8'hFF); // Enable all interrupts
        gpio_in = 8'h00;
        @(posedge clk); #1;
        @(posedge clk); #1;
        gpio_in = 8'h05; // Rising on bits 0 and 2
        @(posedge clk); #1;
        @(posedge clk); #1;
        check_signal(gpio_irq, 1'b1, "IRQ for multiple pins");

        apb_read(4'hC);
        check_val(8'h05, "INT_STAT bits 0 and 2");

        // Test 13: Partial clear
        apb_write(4'hC, 8'h01); // Clear only bit 0
        apb_read(4'hC);
        check_val(8'h04, "INT_STAT bit 2 still set");
        check_signal(gpio_irq, 1'b1, "IRQ still asserted (bit 2)");

        // Test 14: Clear remaining
        apb_write(4'hC, 8'h04);
        @(posedge clk); #1;
        check_signal(gpio_irq, 1'b0, "All IRQs cleared");

        // Test 15: pready always asserted during transaction
        psel = 1; pwrite = 0; paddr = 4'h0; penable = 0;
        @(posedge clk); #1;
        check_signal(pready, 1'b1, "pready asserted in setup");
        penable = 1;
        @(posedge clk); #1;
        check_signal(pready, 1'b1, "pready asserted in access");
        psel = 0; penable = 0;
        @(posedge clk); #1;

        // Test 16: Reset clears everything
        apb_write(4'h0, 8'hFF);
        apb_write(4'h4, 8'hFF);
        apb_write(4'h8, 8'hFF);
        rst = 1;
        @(posedge clk); #1;
        @(posedge clk); #1;
        test_num = test_num + 1;
        if (gpio_out === 8'h00 && gpio_oe === 8'h00 && gpio_irq === 1'b0) begin
            pass_count = pass_count + 1;
        end else begin
            fail_count = fail_count + 1;
            $display("[FAIL] Test %0d: Reset clears all - out=0x%02h oe=0x%02h irq=%b",
                     test_num, gpio_out, gpio_oe, gpio_irq);
        end
        rst = 0;
        @(posedge clk); #1;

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

    // Timeout
    initial begin
        #100000;
        $display("ERROR: Testbench timeout!");
        $display("TEST FAILED");
        $finish;
    end

endmodule
