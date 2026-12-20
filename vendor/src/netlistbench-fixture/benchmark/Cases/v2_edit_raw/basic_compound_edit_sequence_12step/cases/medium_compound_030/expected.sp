* medium_compound_030
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=180n
M2 net2 net3 net4 net5 PMOS W=7.68u L=250n
M100 net6 net7 net4 net5 PMOS w=0.35u l=0.18u
M5 net0 net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 net6 gnd! gnd! NMOS W=2.88u L=360n
M7 net2 net2 gnd! gnd! NMOS W=7.68u L=360n
M102 net6 net6 gnd! gnd! NMOS w=1u l=0.5u
M11 netc netc gnd! gnd! NMOS W=5.76u L=500n
M12 net9 ctrl_f5e42a vdd! vdd! PMOS W=5.76u L=250n
M14 netc net11 vdd! vdd! PMOS W=7.68u L=180n
M15 net11 net11 net12 vdd! PMOS W=2.88u L=250n
L100 net0 vdd! 100n
V100 net3 net0 DC 0.6
M101 vdd! ctrl_f5e42a vdd! vdd! PMOS w=0.5u l=0.35u
.end
