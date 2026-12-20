# Memory read byte alignment

Implement the combinational module `emesh_rdalign` in `solution.v`.

The ports in order are the 64-bit output data_out, three-bit input
addr, two-bit input datamode, and 64-bit input data_in. Copy the upper
32 bits of data_in into the upper 32 bits of data_out.

Select a 32-bit word from data_in using addr[2], with zero selecting the
low word. Number this word's bytes from 0 at the least significant byte
through 3. Use the Verilog conditional operator's four-state merge for
the word selection. For the low 32 output bits, form four bytes as follows.

- Byte 0 is the OR of the four word bytes, each masked by the equality
  of addr[1:0] with its byte index.
- Byte 1 is the OR of word byte 3 masked by mode 1 and address 2,
  and word byte 1 masked by either mode 1 and address 0, mode 2, or mode 3.
- Bytes 2 and 3 are the corresponding word bytes masked by mode 2 or 3.

Here an address means addr[1:0], a mode means datamode, and a mask is
bitwise AND with the replicated four-state logical equality result.
