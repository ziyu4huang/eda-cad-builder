`timescale 1ns/1ps
// -----------------------------------------------------------------------------
// equiv_miter.v — sv kernel ≡ xls kernel, for every state and every input
//
//   i2c_next      = hand-written kernel (rtl/i2c_next.v)
//   i2c_next_ref  = XLS-generated kernel (xls/gen.sh <work> i2c_next_ref), whose
//                   packed out[175:0] = {next_state[138:0], prdata[31:0], pready,
//                   pslverr, scl_oe, sda_oe, irq}
// Both are pure combinational functions of (rst, state, inputs), so a single
// induction step proves the equality for all time (equiv.sby: mode prove).
// This proof is also the layout check: a mismatched field cannot pass.
// -----------------------------------------------------------------------------
module equiv_miter (
    input wire        clk,
    input wire        rst,
    input wire [138:0] state,
    input wire        scl_i,
    input wire        sda_i,
    input wire [7:0]  paddr,
    input wire [31:0] pwdata,
    input wire        psel,
    input wire        penable,
    input wire        pwrite
);
    wire [138:0] n_sv, n_ref;
    wire [31:0]  pr_sv, pr_ref;
    wire         ready_sv, ready_ref, err_sv, err_ref, scl_sv, scl_ref, sda_sv, sda_ref, irq_sv, irq_ref;
    wire [175:0] out_ref;

    i2c_next u_sv (
        .rst(rst), .state(state), .scl_i(scl_i), .sda_i(sda_i),
        .paddr(paddr), .pwdata(pwdata), .psel(psel), .penable(penable), .pwrite(pwrite),
        .next_state(n_sv), .prdata(pr_sv), .pready(ready_sv), .pslverr(err_sv),
        .scl_oe(scl_sv), .sda_oe(sda_sv), .irq(irq_sv)
    );

    i2c_next_ref u_ref (
        .rst(rst), .state(state), .scl_i(scl_i), .sda_i(sda_i),
        .paddr(paddr), .pwdata(pwdata), .psel(psel), .penable(penable), .pwrite(pwrite),
        .out(out_ref)
    );

    assign n_ref    = out_ref[175:37];
    assign pr_ref   = out_ref[36:5];
    assign ready_ref= out_ref[4];
    assign err_ref  = out_ref[3];
    assign scl_ref  = out_ref[2];
    assign sda_ref  = out_ref[1];
    assign irq_ref  = out_ref[0];

    always @(posedge clk) begin
        assert(n_sv == n_ref);
        assert(pr_sv == pr_ref);
        assert(ready_sv == ready_ref);
        assert(err_sv == err_ref);
        assert(scl_sv == scl_ref);
        assert(sda_sv == sda_ref);
        assert(irq_sv == irq_ref);
    end
endmodule
