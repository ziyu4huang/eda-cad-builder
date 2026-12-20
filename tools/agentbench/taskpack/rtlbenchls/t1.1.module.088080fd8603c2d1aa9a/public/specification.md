# OR encoder for asserted indices

Implement the combinational module `ct_rtu_encode_32` in `solution.v`.

The first port x_num is a 5-bit output. The second port x_num_expand
is a 32-bit input. Output bit k is the four-state OR of every input bit
whose index has bit k set. A one-hot input returns the asserted index.
Multiple asserted bits combine their indices by bitwise OR. Zero input
produces zero. A known one dominates unknowns in the same OR.
