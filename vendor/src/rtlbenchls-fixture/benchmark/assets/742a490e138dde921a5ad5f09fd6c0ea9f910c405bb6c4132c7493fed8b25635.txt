# Parameterized unsigned adder with carry

Implement the combinational module `ecc_adder` in `solution.v`.

RADIX defaults to 8 and gives the width of a_i, b_i and s_o.
The ports in order are a_i, b_i, the one-bit input cin_i, s_o and the
one-bit output cout_o. Compute the unsigned sum at width RADIX+1.
Return its low RADIX bits in s_o and its carry bit in cout_o.
Use ordinary Verilog arithmetic so unknown input bits propagate.
