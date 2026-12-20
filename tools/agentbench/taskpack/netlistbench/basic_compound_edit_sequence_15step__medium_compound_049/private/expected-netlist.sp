* medium_compound_049
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr12_1_flat.sp
M104 net0 net1 net2 gnd! NMOS w=2e-6 l=0.35u
M1 net3 net9 net2 gnd! NMOS W=2.88u L=1u
M100 net2 net5 gnd! gnd! NMOS w=1u l=0.24u
M3 net3 net6 net7 vdd! PMOS w=2u L=360n
M4 net0 net6 net8 ctrl_c027c9 PMOS W=480n L=500n
M105 net8 net3 vdd! vdd! NMOS w=2e-6 l=0.18u
M103 net7 net3 vdd! vdd! PMOS w=0.5u l=2.4e-7
M101 net6 net9 gnd! gnd! NMOS w=1u l=0.24u
M8 net10 net6 vdd! vdd! PMOS W=5.76u l=0.00000018
M102 net6 net6 net10 vdd! NMOS w=4u l=2.4e-7
M11 net11 net7 gnd! gnd! NMOS W=960n L=1u
V100 net5 0 DC 0.9
V101 net2 net6 DC 0.6
.end
