# Leading-zero anticipation precode

Implement the combinational module `ct_vfmau_lza_42` in `solution.v`.

The ports in order are outputs lza_p0 and lza_p1, the four-bit
input lza_precod, and the output lza_vld. All outputs are one bit.
Let d, c, b and a be the input bits from most to least significant.
The valid output is the OR of all four bits. The p0 output is
~d & (c | ~b). The p1 output is ~(c | d). Use four-state bitwise logic.
