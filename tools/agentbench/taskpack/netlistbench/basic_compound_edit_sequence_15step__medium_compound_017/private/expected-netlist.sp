* medium_compound_017
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS w=1e-6 L=1u
M100 net1 net1 vdd! vdd! PMOS w=0.8u l=0.35u
M2 net2 net3 net4 net5 PMOS w=0.0000005 L=720n
M3 net5 net7 net4 net5 PMOS W=480n L=720n
M102 net4 net8 vdd! vdd! NMOS w=0.5u l=2.4e-7
M5 net0 net2 gnd! ctrl_539149 NMOS W=1.44u L=180n
M103 net1 net6 gnd! gnd! PMOS w=8u l=2.4e-7
M7 net2 net2 gnd! gnd! NMOS W=3.84u L=720n
M8 net6 net6 gnd! ctrl_1e8dd3 NMOS W=360n L=720n
M104 net8 net9 gnd! gnd! NMOS w=0.35u l=0.18u
M11 net9 net9 gnd! gnd! NMOS w=0.000001 L=360n
M101 gnd! net2 net7 vdd! PMOS w=0.5u l=0.35u
M105 net3 net8 vdd! vdd! PMOS w=1u l=0.18u
V100 vdd! net6 DC 0.6
M106 net8 net6 net6 0 NMOS w=2e-6 l=0.18u
.end
