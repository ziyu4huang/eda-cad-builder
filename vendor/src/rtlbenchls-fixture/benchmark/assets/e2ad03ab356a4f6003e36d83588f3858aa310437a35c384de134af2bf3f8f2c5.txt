# JPEG DC Huffman prefix lookup

Implement the combinational module `jpeg_dht_std_cx_dc` in `solution.v`.

The 16-bit lookup_input_i comes first, followed by the 5-bit lookup_width_o
and the 8-bit lookup_value_o. Match a prefix starting at input bit 15.
Bits after the matching prefix may have any value. An X or Z inside
the tested prefix prevents that match. If no prefix matches, return
zero in both outputs.

| Prefix | Width | Value |
| --- | --- | --- |
| `00` | 2 | 0 |
| `01` | 2 | 1 |
| `10` | 2 | 2 |
| `110` | 3 | 3 |
| `1110` | 4 | 4 |
| `11110` | 5 | 5 |
| `111110` | 6 | 6 |
| `1111110` | 7 | 7 |
| `11111110` | 8 | 8 |
| `111111110` | 9 | 9 |
| `1111111110` | 10 | 10 |
| `11111111110` | 11 | 11 |
