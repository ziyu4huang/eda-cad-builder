# USB transmit request multiplexer

Implement the combinational module `usb_fs_tx_mux` in `solution.v`.

The ports in order are in_tx_pkt_start_i, in_tx_pid_i,
out_tx_pkt_start_i, out_tx_pid_i, tx_pkt_start_o and tx_pid_o.
Each start port is one bit and each PID port is four bits. The output
start is the bitwise OR of both input start signals. Select the out PID
when out_tx_pkt_start_i is high and select the in PID when it is low.
For an X or Z selection, preserve the common bits of both PIDs and drive
X for bits that differ.
