module tb_hdmi_device;
  // Clocks
  reg pclk = 0;
  reg tmds_clk = 0;
  always #5    pclk     = ~pclk;      // 100 MHz pixel clock
  always #0.5  tmds_clk = ~tmds_clk;  // 10× pixel clock (1 GHz)

  // Inputs
  reg [7:0] in_vga_red;
  reg [7:0] in_vga_green;
  reg [7:0] in_vga_blue;
  reg       in_vga_blank;
  reg       in_vga_vsync;
  reg       in_vga_hsync;

  // Instantiate DUT (single instance)
  wire        out_tmds_clk;
  wire        out_tmds_red;
  wire        out_tmds_green;
  wire        out_tmds_blue;
  hdmi_device #(.DDR_ENABLED(0)) dut (
    .pclk          (pclk),
    .tmds_clk      (tmds_clk),
    .in_vga_red    (in_vga_red),
    .in_vga_green  (in_vga_green),
    .in_vga_blue   (in_vga_blue),
    .in_vga_blank  (in_vga_blank),
    .in_vga_vsync  (in_vga_vsync),
    .in_vga_hsync  (in_vga_hsync),
    .out_tmds_red  (out_tmds_red),
    .out_tmds_green(out_tmds_green),
    .out_tmds_blue (out_tmds_blue),
    .out_tmds_clk  (out_tmds_clk)
  );

  // Test case: Active Video
  task test_active_video;
    integer i;
    begin
      $display("=== Test: Active Video ===");
      in_vga_blank = 0;
      in_vga_vsync = 0;
      in_vga_hsync = 0;
      for (i = 0; i < 16; i = i + 1) begin
        @(posedge pclk);
        in_vga_red   = $random;
        in_vga_green = $random;
        in_vga_blue  = $random;
        $display("Cycle %0d: RGB=(%02h,%02h,%02h) => OUT_RED=%b, OUT_CLK=%b", 
                 i, in_vga_red, in_vga_green, in_vga_blue,
                 out_tmds_red, out_tmds_clk);
      end
      $display("=== End Test: Active Video ===\n");
    end
  endtask

  //  Test case: Blanking and Control Codes
  task test_blanking_control;
    begin
      $display("=== Test: Blanking & Control ===");
      in_vga_blank = 1;
      {in_vga_vsync, in_vga_hsync} = 2'b00;
      @(posedge pclk);
      $display("VSYNC=0, HSYNC=0 => OUT_CLK=%b", out_tmds_clk);
      {in_vga_vsync, in_vga_hsync} = 2'b01;
      @(posedge pclk);
      $display("VSYNC=0, HSYNC=1 => OUT_CLK=%b", out_tmds_clk);
      {in_vga_vsync, in_vga_hsync} = 2'b10;
      @(posedge pclk);
      $display("VSYNC=1, HSYNC=0 => OUT_CLK=%b", out_tmds_clk);
      {in_vga_vsync, in_vga_hsync} = 2'b11;
      @(posedge pclk);
      $display("VSYNC=1, HSYNC=1 => OUT_CLK=%b", out_tmds_clk);
      $display("=== End Test: Blanking & Control ===\n");
    end
  endtask

  // Define color bar arrays
  reg [7:0] color_red   [0:5];
  reg [7:0] color_green [0:5];
  reg [7:0] color_blue  [0:5];

  initial begin
    // Initialize standard color bar values (R,G,B)
    color_red[0]   = 8'hFF; color_green[0] = 8'h00; color_blue[0]  = 8'h00; // Red
    color_red[1]   = 8'h00; color_green[1] = 8'hFF; color_blue[1]  = 8'h00; // Green
    color_red[2]   = 8'h00; color_green[2] = 8'h00; color_blue[2]  = 8'hFF; // Blue
    color_red[3]   = 8'hFF; color_green[3] = 8'hFF; color_blue[3]  = 8'h00; // Yellow
    color_red[4]   = 8'h00; color_green[4] = 8'hFF; color_blue[4]  = 8'hFF; // Cyan
    color_red[5]   = 8'hFF; color_green[5] = 8'h00; color_blue[5]  = 8'hFF; // Magenta
  end

  //  Test case: Color Bars Sequence
  task test_color_bars;
    integer i;
    begin
      $display("=== Test: Color Bars ===");
      in_vga_blank = 0;
      in_vga_vsync = 0;
      in_vga_hsync = 0;
      for (i = 0; i < 6; i = i + 1) begin
        @(posedge pclk);
        in_vga_red   = color_red[i];
        in_vga_green = color_green[i];
        in_vga_blue  = color_blue[i];
        $display("Color Bar %0d: RGB=(%02h,%02h,%02h) => OUT_RED=%b", 
                 i, in_vga_red, in_vga_green, in_vga_blue, out_tmds_red);
      end
      $display("=== End Test: Color Bars ===\n");
    end
  endtask

  //  Test case: Random Sync Pulses
  task test_random_sync;
    integer i;
    begin
      $display("=== Test: Random Sync Pulses ===");
      in_vga_blank = 1;
      for (i = 0; i < 8; i = i + 1) begin
        @(posedge pclk);
        in_vga_vsync = $urandom_range(0,1);
        in_vga_hsync = $urandom_range(0,1);
        $display("Cycle %0d: VSYNC=%b, HSYNC=%b => OUT_CLK=%b", 
                 i, in_vga_vsync, in_vga_hsync, out_tmds_clk);
      end
      $display("=== End Test: Random Sync Pulses ===\n");
    end
  endtask

  //  Test case: Edge Transitions
  task test_edge_transitions;
    integer i;
    begin
      $display("=== Test: Edge Transitions ===");
      in_vga_vsync = 0;
      in_vga_hsync = 0;
      for (i = 0; i < 10; i = i + 1) begin
        @(posedge pclk);
        in_vga_blank = ~in_vga_blank;
        in_vga_red   = i;
        in_vga_green = ~i;
        in_vga_blue  = i ^ 8'hFF;
        $display("Cycle %0d: BLANK=%b, RGB=(%02h,%02h,%02h) => OUT_CLK=%b, OUT_RED=%b", 
                 i, in_vga_blank, in_vga_red, in_vga_green, in_vga_blue,
                 out_tmds_clk, out_tmds_red);
      end
      $display("=== End Test: Edge Transitions ===\n");
    end
  endtask

  // Run tests
  initial begin
    // Global reset and init
    in_vga_red   = 8'h00;
    in_vga_green = 8'h00;
    in_vga_blue  = 8'h00;
    in_vga_blank = 1;
    in_vga_vsync = 0;
    in_vga_hsync = 0;
    #100;

    test_active_video();
    test_blanking_control();
    test_color_bars();
    test_random_sync();
    test_edge_transitions();

    $display("All tests completed.\n");
    #100;
    $finish;
  end

endmodule

