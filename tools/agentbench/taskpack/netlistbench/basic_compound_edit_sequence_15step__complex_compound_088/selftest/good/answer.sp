* complex_compound_088
* source_path=corpus/db/complex/align_single_ended_two_stage_LG_pnmos_4_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n L=130n
M1 net2 net1 gnd! vdd! PMOS W=1.44u L=1u
M2 net3 net2 vdd! vdd! PMOS W=960n L=1u
M101 net4 net0 vdd! vdd! PMOS w=0.8u l=0.24u
M4 net3 net3 gnd! gnd! NMOS w=0.000001 L=180n
M5 net0 net5 net6 gnd! NMOS W=480n L=250n
M6 net2 net7 net6 net8 NMOS W=2.88u L=360n
M7 ctrl_1b62ef net8 gnd! gnd! NMOS W=960n L=1u
M8 net4 net3 gnd! gnd! NMOS W=720n L=250n
M9 net8 net8 gnd! gnd! NMOS W=1.44u L=180n
M102 net9 net10 gnd! gnd! NMOS w=0.8u l=0.18u
M11 net10 net10 gnd! gnd! NMOS W=7.68u l=0.0000005
M12 net8 net9 net9 vdd! PMOS W=5.76u L=250n
M103 net9 net9 vdd! vdd! NMOS w=0.8u l=0.24u
M15 net11 net12 net13 gnd! NMOS W=720n L=360n
M16 net12 net13 gnd! gnd! NMOS W=720n L=1u
M17 net11 net11 vdd! net13 PMOS W=1.44u L=360n
M100 net12 net11 vdd! vdd! NMOS w=4u l=0.5u
L100 net13 gnd! 1n
I100 net1 net0 DC 35u
R100 net6 net10 2e4
.end
