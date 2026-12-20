# Six-bit index expansion

Implement the combinational module `ct_rtu_expand_64` in `solution.v`.

The six-bit input x_num precedes the 64-bit output x_num_expand. Output bit
k is the four-state logical equality of x_num with binary index k. A known
bit that disagrees with k forces that output low, even when other input bits
are unknown. A fully known input selects exactly one output bit.
