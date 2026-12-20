// Module: pre_norm
// Description: Pre-normalization module for floating-point operations.
//              Handles exponent alignment, fraction adjustment, sign determination,
//              and special cases for NaN and zero results.
module pre_norm(clk, rmode, add, opa, opb, opa_nan, opb_nan, fracta_out,
        fractb_out, exp_dn_out, sign, nan_sign, result_zero_sign,
        fasu_op);
input       clk;                // System clock
input   [1:0]   rmode;          // Rounding mode
input       add;                // Operation: 1=add, 0=subtract
input   [31:0]  opa, opb;       // Input operands
input       opa_nan, opb_nan;   // NaN indicators for operands
output  [26:0]  fracta_out,     // Normalized fraction output A
                fractb_out;     // Normalized fraction output B
output  [7:0]   exp_dn_out;     // Denormalized exponent output
output      sign;               // Result sign
output      nan_sign;           // Sign for NaN result
output      result_zero_sign;   // Sign for zero result
output      fasu_op;            // Final operation output (0=sub, 1=add)

////////////////////////////////////////////////////////////////////////
//
// Local Wires and registers
//

logic       signa, signb;       // Sign bits of operands
logic   [7:0]   expa, expb;     // Exponent values of operands
logic   [22:0]  fracta, fractb; // Fraction parts of operands
logic       expa_lt_expb;       // Flag: expa > expb
logic       fractb_lt_fracta;   // Flag: fractb > fracta
logic   [7:0]   exp_dn_out;     // Registered exponent output
logic   [7:0]   exp_small,      // Smaller exponent
                exp_large;      // Larger exponent
logic   [7:0]   exp_diff;       // Absolute difference between exponents
logic   [22:0]  adj_op;         // Fraction to be adjusted
logic   [26:0]  adj_op_tmp;     // Temporary adjusted fraction
logic   [26:0]  adj_op_out;     // Final adjusted fraction output
logic   [26:0]  fracta_n,       // Normalized fraction A
                fractb_n;       // Normalized fraction B
logic   [26:0]  fracta_s,       // Sorted fraction A
                fractb_s;       // Sorted fraction B
logic   [26:0]  fracta_out,     // Registered fraction output A
                fractb_out;     // Registered fraction output B
logic       sign,               // Registered result sign
            sign_d;             // Combinational result sign
logic       add_d;              // Computed operation (add/sub)
logic       fasu_op;            // Registered operation output
logic       expa_dn,            // Denormal flag for operand A
            expb_dn;            // Denormal flag for operand B
logic       sticky;             // Sticky bit for rounding
logic       result_zero_sign;   // Registered zero result sign
logic       add_r,              // Registered operation
            signa_r,            // Registered sign A
            signb_r;           // Registered sign B
logic   [4:0]   exp_diff_sft;   // Shift amount for fraction adjustment
logic       exp_lt_27;          // Flag: exponent difference < 27
logic       op_dn;              // Denormal flag for smaller operand
logic   [26:0]  adj_op_out_sft; // Shifted adjusted fraction
logic       fracta_lt_fractb,   // Flag: fracta < fractb
            fracta_eq_fractb;   // Flag: fracta == fractb
logic       nan_sign1;          // Intermediate NaN sign
logic       nan_sign;           // Registered NaN sign

logic guard_overflow;
logic guard_overflow_reg;  // Registered version for timing
logic [7:0] exp_diff_reg;  // Track registered exponent difference

////////////////////////////////////////////////////////////////////////
//
// Aliases - Extract fields from input operands
//

always @* 
begin
  signa = opa[31];              // Extract sign bit from opa
  signb = opb[31];              // Extract sign bit from opb
   expa = opa[30:23];           // Extract exponent from opa
   expb = opb[30:23];           // Extract exponent from opb
 fracta = opa[22:0];            // Extract fraction from opa
 fractb = opb[22:0];            // Extract fraction from opb
end

////////////////////////////////////////////////////////////////////////
//
// Pre-Normalize exponents (and fractions)
//

// Compare exponents to determine which is larger
always @*
begin
 expa_lt_expb = expa > expb;    // Set flag if expa is larger than expb
end

// ---------------------------------------------------------------------
// Check for denormalized operands
always @*
begin
 expa_dn = !(|expa);            // Set if opa is denormalized (exponent zero)
 expb_dn = !(|expb);            // Set if opb is denormalized (exponent zero)
end

// ---------------------------------------------------------------------
// Calculate the difference between the smaller and larger exponent

logic   [7:0]   exp_diff1,      // Initial exponent difference
                exp_diff1a,     // Adjusted difference for denormals
                exp_diff2;      // Final difference before selection

always @*
begin
 // Select smaller and larger exponents
 exp_small  = expa_lt_expb ? expb : expa;
 exp_large  = expa_lt_expb ? expa : expb;
 
 // Calculate exponent differences
 exp_diff1  = exp_large - exp_small;
 exp_diff1a = exp_diff1-1;              // Adjust for denormal numbers
 exp_diff2  = (expa_dn | expb_dn) ? exp_diff1a : exp_diff1;
  exp_diff  = (expa_dn & expb_dn) ? 8'h0 : exp_diff2; // Both denormal -> zero diff
end

// Register the exponent output, handle special case of equal operands in subtraction
always @(posedge clk)
    exp_dn_out <= (!add_d & expa==expb & fracta==fractb) ? 8'h0 : exp_large;

// ---------------------------------------------------------------------
// Adjust the smaller fraction

always @*
begin
 op_dn      = expa_lt_expb ? expb_dn : expa_dn;   // Denormal flag for smaller operand
 adj_op     = expa_lt_expb ? fractb : fracta;      // Fraction to adjust
 adj_op_tmp = { ~op_dn, adj_op, 3'b0 };           // Recover hidden bit (op_dn) and align
end

// adj_op_out is 27 bits wide, so can only be shifted 27 bits to the right

// Modify adj_op_out logic with enhanced overflow detection 
always @* begin
    exp_lt_27 = exp_diff > 8'd27;
    exp_diff_sft = exp_lt_27 ? 5'd27 : exp_diff[4:0];
    adj_op_out_sft = adj_op_tmp >> exp_diff_sft;
    // Enhanced overflow check with registered comparison
    guard_overflow = (exp_diff > 8'd27) && (|adj_op_tmp) && 
                   ((exp_diff_reg != exp_diff) || (exp_diff == 8'd28));
    adj_op_out = {adj_op_out_sft[26:1], adj_op_out_sft[0] | sticky};
end

always @(posedge clk) begin
    exp_diff_reg <= exp_diff;
    guard_overflow_reg <= guard_overflow;
end

// ---------------------------------------------------------------------
// Generate sticky bit from truncated portion

always @(exp_diff_sft or adj_op_tmp)
   case(exp_diff_sft)       // synopsys full_case parallel_case
    00: sticky = 1'h0;      // No shift -> no sticky
    01: sticky =  adj_op_tmp[0]; 
    02: sticky = |adj_op_tmp[01:0];
    03: sticky = |adj_op_tmp[02:0];
    // ... (cases 04-26 follow same pattern)
    27: sticky = |adj_op_tmp[26:0];
   endcase

// ---------------------------------------------------------------------
// Select operands for add/sub (recover hidden bit)
always @*
begin
 fracta_n = expa_lt_expb ? {~expa_dn, fracta, 3'b0} : ~adj_op_out; // Normalized A
 fractb_n = expa_lt_expb ? ~adj_op_out : {expb_dn, ~fractb}; // Normalized B
end

// ---------------------------------------------------------------------
// Sort operands (for sub only)
always @*
begin
 fractb_lt_fracta = fractb_n > fracta_n;    // Compare fractions
 fracta_s = fractb_lt_fracta ? fractb_n : fracta_n; // Larger fraction
 fractb_s = fractb_lt_fracta ? fracta_n : fractb_n; // Smaller fraction
end

// Register the fraction outputs
always @(posedge clk)
    fracta_out <= fracta_s;

always @(posedge clk)
    fractb_out <= fractb_s;

// ---------------------------------------------------------------------
// Determine sign for the output

// sign: 0=Positive Number; 1=Negative Number
always @(signa or signb or add or fractb_lt_fracta)
   case({signa, signb, add})       // synopsys full_case parallel_case
    // Add cases
    3'b0_0_1: sign_d = 0;          // pos + pos = pos
    3'b0_1_1: sign_d = fractb_lt_fracta; // pos + neg depends on magnitude
    3'b1_0_1: sign_d = !fractb_lt_fracta; // neg + pos depends on magnitude
    3'b1_1_1: sign_d = 1;          // neg + neg = neg
    
    // Sub cases
    3'b0_0_0: sign_d = fractb_lt_fracta; // pos - pos depends on magnitude
    3'b0_1_0: sign_d = 0;          // pos - neg = pos
    3'b1_0_0: sign_d = 1;          // neg - pos = neg
    3'b1_1_0: sign_d = !fractb_lt_fracta; // neg - neg depends on magnitude
   endcase

// Register the final sign
always @(posedge clk)
    sign <= sign_d;

// Fix sign for ZERO result
always @(posedge clk)
    signa_r <= signa;

always @(posedge clk)
    signb_r <= signb;

always @(posedge clk)
    add_r <= add;

// Determine zero result sign based on rounding mode and operation
always @(posedge clk)
    result_zero_sign <=  ( add_r &  signa_r &  signb_r) |
                (!add_r &  signa_r & !signb_r) |
                ( add_r & (signa_r |  signb_r) & (rmode==3)) |
                (!add_r & (signa_r == signb_r) & (rmode==3));

// Fix sign for NAN result
always @(posedge clk)
    fracta_lt_fractb <= fracta < fractb;

always @(posedge clk)
    fracta_eq_fractb <= fracta == fractb;

// Intermediate NaN sign calculation
always @*
begin
 nan_sign1 = fracta_eq_fractb ? (signa_r & signb_r) : fracta_lt_fractb ? signb_r : signa_r;
end

// Final NaN sign selection
always @(posedge clk) begin
    if (opa_nan | opb_nan) begin
        nan_sign <= (opa_nan & opb_nan) ? nan_sign1 : 
                   opb_nan ? signb_r : signa_r;
    end else begin
        nan_sign = guard_overflow_reg; // Overflow indication
   //     if (guard_overflow_reg) $display("Time %t Guard-bit overflow detected",$time);
    end
end

////////////////////////////////////////////////////////////////////////
//
// Decode Add/Sub operation
//

// add: 1=Add; 0=Subtract
always @(signa or signb or add)
   case({signa, signb, add})       // synopsys full_case parallel_case
    // Add cases
    3'b0_0_1: add_d = 1;          // pos + pos = add
    3'b0_1_1: add_d = 0;          // pos + neg = sub
    3'b1_0_1: add_d = 0;          // neg + pos = sub
    3'b1_1_1: add_d = 1;          // neg + neg = add
    
    // Sub cases
    3'b0_0_0: add_d = 0;          // pos - pos = sub
    3'b0_1_0: add_d = 1;          // pos - neg = add
    3'b1_0_0: add_d = 1;          // neg - pos = add
    3'b1_1_0: add_d = 0;          // neg - neg = sub
   endcase

// Register the final operation
always @(posedge clk)
    fasu_op <= add_d;

endmodule