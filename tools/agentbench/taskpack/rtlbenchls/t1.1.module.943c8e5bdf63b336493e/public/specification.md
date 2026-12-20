# JPEG DC Huffman prefix lookup

Implement the combinational module `jpeg_dht_std_y_dc` in `solution.v`.

The 16-bit lookup_input_i comes first, followed by the 5-bit lookup_width_o
and the 8-bit lookup_value_o. Match a prefix starting at input bit 15.
Bits after the matching prefix may have any value. An X or Z inside
the tested prefix prevents that match. If no prefix matches, return
zero in both outputs.

| Prefix | Width | Value |
| --- | --- | --- |
| `00` | 2 | 0 |
| `010` | 3 | 1 |
| `011` | 3 | 2 |
| `100` | 3 | 3 |
| `101` | 3 | 4 |
| `110` | 3 | 5 |
| `1110` | 4 | 6 |
| `11110` | 5 | 7 |
| `111110` | 6 | 8 |
| `1111110` | 7 | 9 |
| `11111110` | 8 | 10 |
| `111111110` | 9 | 11 |
