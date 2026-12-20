module hash_func(clk,rst,
    stall,
    tuple_in,
    initval,
    tuple_in_valid,
    hashed,
    hashed_valid
);
input clk;
input rst;
input stall;
input [31:0] initval;
input tuple_t tuple_in;
input tuple_in_valid;
output logic hashed_valid;
output logic [31:0] hashed;

logic [31:0] a;
logic [31:0] b;
logic [31:0] c;
logic [31:0] a1;
logic [31:0] b1;
logic [31:0] c1;
logic [31:0] a2;
logic [31:0] b2;
logic [31:0] c2;
logic [31:0] a3;
logic [31:0] b3;
logic [31:0] c3;
logic [31:0] a4;
logic [31:0] b4;
logic [31:0] c4;
logic [31:0] a5;
logic [31:0] b5;
logic [31:0] c5;
logic [31:0] a6;
logic [31:0] b6;
logic [31:0] c6;

logic valid;
logic valid1;
logic valid2;
logic valid3;
logic valid4;
logic valid5;

logic [3:0] round;
logic [95:0] key;
assign key = {tuple_in.sIP,tuple_in.sPort,tuple_in.dIP,tuple_in.dPort};

//pipelined design
always@(posedge clk)begin
    if(rst || stall) begin
        valid  <= 0;
        valid1 <= 0;
        valid2 <= 0;
        valid3 <= 0;
        valid4 <= 0;
        valid5 <= 0;

        hashed_valid <= 0;

        a  <= 0;
        a1 <= 0;
        a2 <= 0;
        a3 <= 0;
        a4 <= 0;
        a5 <= 0;
        a6 <= 0;

        b  <= 0;
        b1 <= 0;
        b2 <= 0;
        b3 <= 0;
        b4 <= 0;
        b5 <= 0;
        b6 <= 0;

        c  <= 0;
        c1 <= 0;
        c2 <= 0;
        c3 <= 0;
        c4 <= 0;
        c5 <= 0;
        c6 <= 0;

        hashed <= 0;
    end else begin
        valid <= tuple_in_valid;
        valid1 <= valid;
        valid2 <= valid1;
        valid3 <= valid2;
        valid4 <= valid3;
        valid5 <= valid4;
        hashed_valid <= valid5;

        a <= 32'hdeadbeef + key[95:64] + initval;
        b <= 32'hdeadbeef + key[63:32] + initval;
        c <= 32'hdeadbeef + key[31:0] + initval;

        a1 <= a;
        b1 <= b;
        c1 <= (c ^ b) - {b[17:0],b[31:18]};

        a2 <= (a1 ^ c1) - {c1[20:0],c1[31:21]};
        b2 <= b1;
        c2 <= (c1 ^ b1) - {b1[19:0],b1[31:20]};

        a3 <= (a2 ^ c2) - {c2[6:0],c2[31:7]};
        b3 <= (b2 ^ a2) - {a2[6:0],a2[31:7]};
        c3 <= c2;

        a4 <= a3;
        b4 <= b3;
        c4 <= (c3 ^ b3) - {b3[14:0],b3[31:15]};

        a5 <= (a4 ^ c4) - {c4[28:0],c4[31:29]};
        b5 <= b4;
        c5 <= c4;

        a6 <= (a5 ^ c5) - {c5[17:0],c5[31:18]};
        b6 <= (b5 ^ c5) - {a5[17:0],a5[31:18]};
        c6 <= c5;

        hashed <= (c6 ^ a6) - {a6[7:0],a6[31:8]};
    end
end

endmodule
