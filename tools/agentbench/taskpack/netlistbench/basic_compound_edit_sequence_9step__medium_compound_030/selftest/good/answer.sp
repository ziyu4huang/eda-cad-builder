* medium_compound_030
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=180n
M2 net2 net3 net4 net5 PMOS W=7.68u L=250n
M4 net4 gnd! vdd! vdd! PMOS W=3.84u L=1u
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 net6 gnd! gnd! NMOS W=2.88u L=360n
M7 net2 net2 gnd! gnd! NMOS W=7.68u L=360n
M8 net6 net6 gnd! gnd! NMOS W=5.76u L=180n
M100 net9 net9 gnd! gnd! PMOS w=0.5u l=0.5u
M11 net10 net10 gnd! gnd! NMOS W=5.76u L=500n
M12 net9 net8 vdd! vdd! PMOS W=5.76u l=0.24u
M13 net8 net8 vdd! vdd! PMOS W=360n L=720n
M101 net10 net11 vdd! vdd! NMOS w=2e-6 l=0.24u
I100 net9 net1 DC 20u
.end
