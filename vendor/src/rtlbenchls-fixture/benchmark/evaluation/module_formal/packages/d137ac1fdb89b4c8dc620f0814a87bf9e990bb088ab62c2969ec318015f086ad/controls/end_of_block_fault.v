module jpeg_dht_std_y_ac(input wire [15:0] lookup_input_i,
    output reg [4:0] lookup_width_o, output reg [7:0] lookup_value_o);
always @* begin
    lookup_width_o = 5'd0;
    lookup_value_o = 8'd0;
    case (lookup_input_i[15:0])
            16'hff82: begin lookup_width_o = 5'd16; lookup_value_o = 8'h09; end
            16'hff83: begin lookup_width_o = 5'd16; lookup_value_o = 8'h0a; end
            16'hff84: begin lookup_width_o = 5'd16; lookup_value_o = 8'h16; end
            16'hff85: begin lookup_width_o = 5'd16; lookup_value_o = 8'h17; end
            16'hff86: begin lookup_width_o = 5'd16; lookup_value_o = 8'h18; end
            16'hff87: begin lookup_width_o = 5'd16; lookup_value_o = 8'h19; end
            16'hff88: begin lookup_width_o = 5'd16; lookup_value_o = 8'h1a; end
            16'hff89: begin lookup_width_o = 5'd16; lookup_value_o = 8'h25; end
            16'hff8a: begin lookup_width_o = 5'd16; lookup_value_o = 8'h26; end
            16'hff8b: begin lookup_width_o = 5'd16; lookup_value_o = 8'h27; end
            16'hff8c: begin lookup_width_o = 5'd16; lookup_value_o = 8'h28; end
            16'hff8d: begin lookup_width_o = 5'd16; lookup_value_o = 8'h29; end
            16'hff8e: begin lookup_width_o = 5'd16; lookup_value_o = 8'h2a; end
            16'hff8f: begin lookup_width_o = 5'd16; lookup_value_o = 8'h34; end
            16'hff90: begin lookup_width_o = 5'd16; lookup_value_o = 8'h35; end
            16'hff91: begin lookup_width_o = 5'd16; lookup_value_o = 8'h36; end
            16'hff92: begin lookup_width_o = 5'd16; lookup_value_o = 8'h37; end
            16'hff93: begin lookup_width_o = 5'd16; lookup_value_o = 8'h38; end
            16'hff94: begin lookup_width_o = 5'd16; lookup_value_o = 8'h39; end
            16'hff95: begin lookup_width_o = 5'd16; lookup_value_o = 8'h3a; end
            16'hff96: begin lookup_width_o = 5'd16; lookup_value_o = 8'h43; end
            16'hff97: begin lookup_width_o = 5'd16; lookup_value_o = 8'h44; end
            16'hff98: begin lookup_width_o = 5'd16; lookup_value_o = 8'h45; end
            16'hff99: begin lookup_width_o = 5'd16; lookup_value_o = 8'h46; end
            16'hff9a: begin lookup_width_o = 5'd16; lookup_value_o = 8'h47; end
            16'hff9b: begin lookup_width_o = 5'd16; lookup_value_o = 8'h48; end
            16'hff9c: begin lookup_width_o = 5'd16; lookup_value_o = 8'h49; end
            16'hff9d: begin lookup_width_o = 5'd16; lookup_value_o = 8'h4a; end
            16'hff9e: begin lookup_width_o = 5'd16; lookup_value_o = 8'h53; end
            16'hff9f: begin lookup_width_o = 5'd16; lookup_value_o = 8'h54; end
            16'hffa0: begin lookup_width_o = 5'd16; lookup_value_o = 8'h55; end
            16'hffa1: begin lookup_width_o = 5'd16; lookup_value_o = 8'h56; end
            16'hffa2: begin lookup_width_o = 5'd16; lookup_value_o = 8'h57; end
            16'hffa3: begin lookup_width_o = 5'd16; lookup_value_o = 8'h58; end
            16'hffa4: begin lookup_width_o = 5'd16; lookup_value_o = 8'h59; end
            16'hffa5: begin lookup_width_o = 5'd16; lookup_value_o = 8'h5a; end
            16'hffa6: begin lookup_width_o = 5'd16; lookup_value_o = 8'h63; end
            16'hffa7: begin lookup_width_o = 5'd16; lookup_value_o = 8'h64; end
            16'hffa8: begin lookup_width_o = 5'd16; lookup_value_o = 8'h65; end
            16'hffa9: begin lookup_width_o = 5'd16; lookup_value_o = 8'h66; end
            16'hffaa: begin lookup_width_o = 5'd16; lookup_value_o = 8'h67; end
            16'hffab: begin lookup_width_o = 5'd16; lookup_value_o = 8'h68; end
            16'hffac: begin lookup_width_o = 5'd16; lookup_value_o = 8'h69; end
            16'hffad: begin lookup_width_o = 5'd16; lookup_value_o = 8'h6a; end
            16'hffae: begin lookup_width_o = 5'd16; lookup_value_o = 8'h73; end
            16'hffaf: begin lookup_width_o = 5'd16; lookup_value_o = 8'h74; end
            16'hffb0: begin lookup_width_o = 5'd16; lookup_value_o = 8'h75; end
            16'hffb1: begin lookup_width_o = 5'd16; lookup_value_o = 8'h76; end
            16'hffb2: begin lookup_width_o = 5'd16; lookup_value_o = 8'h77; end
            16'hffb3: begin lookup_width_o = 5'd16; lookup_value_o = 8'h78; end
            16'hffb4: begin lookup_width_o = 5'd16; lookup_value_o = 8'h79; end
            16'hffb5: begin lookup_width_o = 5'd16; lookup_value_o = 8'h7a; end
            16'hffb6: begin lookup_width_o = 5'd16; lookup_value_o = 8'h83; end
            16'hffb7: begin lookup_width_o = 5'd16; lookup_value_o = 8'h84; end
            16'hffb8: begin lookup_width_o = 5'd16; lookup_value_o = 8'h85; end
            16'hffb9: begin lookup_width_o = 5'd16; lookup_value_o = 8'h86; end
            16'hffba: begin lookup_width_o = 5'd16; lookup_value_o = 8'h87; end
            16'hffbb: begin lookup_width_o = 5'd16; lookup_value_o = 8'h88; end
            16'hffbc: begin lookup_width_o = 5'd16; lookup_value_o = 8'h89; end
            16'hffbd: begin lookup_width_o = 5'd16; lookup_value_o = 8'h8a; end
            16'hffbe: begin lookup_width_o = 5'd16; lookup_value_o = 8'h92; end
            16'hffbf: begin lookup_width_o = 5'd16; lookup_value_o = 8'h93; end
            16'hffc0: begin lookup_width_o = 5'd16; lookup_value_o = 8'h94; end
            16'hffc1: begin lookup_width_o = 5'd16; lookup_value_o = 8'h95; end
            16'hffc2: begin lookup_width_o = 5'd16; lookup_value_o = 8'h96; end
            16'hffc3: begin lookup_width_o = 5'd16; lookup_value_o = 8'h97; end
            16'hffc4: begin lookup_width_o = 5'd16; lookup_value_o = 8'h98; end
            16'hffc5: begin lookup_width_o = 5'd16; lookup_value_o = 8'h99; end
            16'hffc6: begin lookup_width_o = 5'd16; lookup_value_o = 8'h9a; end
            16'hffc7: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha2; end
            16'hffc8: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha3; end
            16'hffc9: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha4; end
            16'hffca: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha5; end
            16'hffcb: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha6; end
            16'hffcc: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha7; end
            16'hffcd: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha8; end
            16'hffce: begin lookup_width_o = 5'd16; lookup_value_o = 8'ha9; end
            16'hffcf: begin lookup_width_o = 5'd16; lookup_value_o = 8'haa; end
            16'hffd0: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb2; end
            16'hffd1: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb3; end
            16'hffd2: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb4; end
            16'hffd3: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb5; end
            16'hffd4: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb6; end
            16'hffd5: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb7; end
            16'hffd6: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb8; end
            16'hffd7: begin lookup_width_o = 5'd16; lookup_value_o = 8'hb9; end
            16'hffd8: begin lookup_width_o = 5'd16; lookup_value_o = 8'hba; end
            16'hffd9: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc2; end
            16'hffda: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc3; end
            16'hffdb: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc4; end
            16'hffdc: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc5; end
            16'hffdd: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc6; end
            16'hffde: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc7; end
            16'hffdf: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc8; end
            16'hffe0: begin lookup_width_o = 5'd16; lookup_value_o = 8'hc9; end
            16'hffe1: begin lookup_width_o = 5'd16; lookup_value_o = 8'hca; end
            16'hffe2: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd2; end
            16'hffe3: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd3; end
            16'hffe4: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd4; end
            16'hffe5: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd5; end
            16'hffe6: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd6; end
            16'hffe7: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd7; end
            16'hffe8: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd8; end
            16'hffe9: begin lookup_width_o = 5'd16; lookup_value_o = 8'hd9; end
            16'hffea: begin lookup_width_o = 5'd16; lookup_value_o = 8'hda; end
            16'hffeb: begin lookup_width_o = 5'd16; lookup_value_o = 8'he1; end
            16'hffec: begin lookup_width_o = 5'd16; lookup_value_o = 8'he2; end
            16'hffed: begin lookup_width_o = 5'd16; lookup_value_o = 8'he3; end
            16'hffee: begin lookup_width_o = 5'd16; lookup_value_o = 8'he4; end
            16'hffef: begin lookup_width_o = 5'd16; lookup_value_o = 8'he5; end
            16'hfff0: begin lookup_width_o = 5'd16; lookup_value_o = 8'he6; end
            16'hfff1: begin lookup_width_o = 5'd16; lookup_value_o = 8'he7; end
            16'hfff2: begin lookup_width_o = 5'd16; lookup_value_o = 8'he8; end
            16'hfff3: begin lookup_width_o = 5'd16; lookup_value_o = 8'he9; end
            16'hfff4: begin lookup_width_o = 5'd16; lookup_value_o = 8'hea; end
            16'hfff5: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf1; end
            16'hfff6: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf2; end
            16'hfff7: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf3; end
            16'hfff8: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf4; end
            16'hfff9: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf5; end
            16'hfffa: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf6; end
            16'hfffb: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf7; end
            16'hfffc: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf8; end
            16'hfffd: begin lookup_width_o = 5'd16; lookup_value_o = 8'hf9; end
            16'hfffe: begin lookup_width_o = 5'd16; lookup_value_o = 8'hfa; end
    endcase
    case (lookup_input_i[15:1])
            15'h7fc0: begin lookup_width_o = 5'd15; lookup_value_o = 8'h82; end
    endcase
    case (lookup_input_i[15:4])
            12'hff4: begin lookup_width_o = 5'd12; lookup_value_o = 8'h24; end
            12'hff5: begin lookup_width_o = 5'd12; lookup_value_o = 8'h33; end
            12'hff6: begin lookup_width_o = 5'd12; lookup_value_o = 8'h62; end
            12'hff7: begin lookup_width_o = 5'd12; lookup_value_o = 8'h72; end
    endcase
    case (lookup_input_i[15:5])
            11'h7f6: begin lookup_width_o = 5'd11; lookup_value_o = 8'h15; end
            11'h7f7: begin lookup_width_o = 5'd11; lookup_value_o = 8'h52; end
            11'h7f8: begin lookup_width_o = 5'd11; lookup_value_o = 8'hd1; end
            11'h7f9: begin lookup_width_o = 5'd11; lookup_value_o = 8'hf0; end
    endcase
    case (lookup_input_i[15:6])
            10'h3f6: begin lookup_width_o = 5'd10; lookup_value_o = 8'h08; end
            10'h3f7: begin lookup_width_o = 5'd10; lookup_value_o = 8'h23; end
            10'h3f8: begin lookup_width_o = 5'd10; lookup_value_o = 8'h42; end
            10'h3f9: begin lookup_width_o = 5'd10; lookup_value_o = 8'hb1; end
            10'h3fa: begin lookup_width_o = 5'd10; lookup_value_o = 8'hc1; end
    endcase
    case (lookup_input_i[15:7])
            9'h1f6: begin lookup_width_o = 5'd9; lookup_value_o = 8'h14; end
            9'h1f7: begin lookup_width_o = 5'd9; lookup_value_o = 8'h32; end
            9'h1f8: begin lookup_width_o = 5'd9; lookup_value_o = 8'h81; end
            9'h1f9: begin lookup_width_o = 5'd9; lookup_value_o = 8'h91; end
            9'h1fa: begin lookup_width_o = 5'd9; lookup_value_o = 8'ha1; end
    endcase
    case (lookup_input_i[15:8])
            8'hf8: begin lookup_width_o = 5'd8; lookup_value_o = 8'h07; end
            8'hf9: begin lookup_width_o = 5'd8; lookup_value_o = 8'h22; end
            8'hfa: begin lookup_width_o = 5'd8; lookup_value_o = 8'h71; end
    endcase
    case (lookup_input_i[15:9])
            7'h78: begin lookup_width_o = 5'd7; lookup_value_o = 8'h06; end
            7'h79: begin lookup_width_o = 5'd7; lookup_value_o = 8'h13; end
            7'h7a: begin lookup_width_o = 5'd7; lookup_value_o = 8'h51; end
            7'h7b: begin lookup_width_o = 5'd7; lookup_value_o = 8'h61; end
    endcase
    case (lookup_input_i[15:10])
            6'h3a: begin lookup_width_o = 5'd6; lookup_value_o = 8'h31; end
            6'h3b: begin lookup_width_o = 5'd6; lookup_value_o = 8'h41; end
    endcase
    case (lookup_input_i[15:11])
            5'h1a: begin lookup_width_o = 5'd5; lookup_value_o = 8'h05; end
            5'h1b: begin lookup_width_o = 5'd5; lookup_value_o = 8'h12; end
            5'h1c: begin lookup_width_o = 5'd5; lookup_value_o = 8'h21; end
    endcase
    case (lookup_input_i[15:12])
            4'ha: begin lookup_width_o = 5'd4; lookup_value_o = 8'h5a; end
            4'hb: begin lookup_width_o = 5'd4; lookup_value_o = 8'h04; end
            4'hc: begin lookup_width_o = 5'd4; lookup_value_o = 8'h11; end
    endcase
    case (lookup_input_i[15:13])
            3'h4: begin lookup_width_o = 5'd3; lookup_value_o = 8'h03; end
    endcase
    case (lookup_input_i[15:14])
            2'h0: begin lookup_width_o = 5'd2; lookup_value_o = 8'h01; end
            2'h1: begin lookup_width_o = 5'd2; lookup_value_o = 8'h02; end
    endcase
end
endmodule
