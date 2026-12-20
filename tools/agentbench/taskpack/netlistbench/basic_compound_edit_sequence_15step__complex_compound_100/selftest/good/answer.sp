* complex_compound_100
* source_path=corpus/db/complex/align_single_ended_current_mirror_pmos_LG_pmos_l1_cr4_2_flat.sp
M1 net1 net1 vdd! net7 PMOS W=480n L=1u
M2 net2 net4 net4 net5 PMOS W=3.84u L=360n
M101 net6 net7 net4 net5 NMOS w=1u l=0.24u
M100 net0 net2 gnd! gnd! NMOS w=0.35u l=0.5u
M6 net1 net6 gnd! gnd! NMOS W=3.84u L=360n
M7 net2 net2 gnd! gnd! NMOS W=480n L=720n
M8 net6 net6 gnd! gnd! NMOS W=360n L=1u
M9 net8 net9 gnd! gnd! NMOS W=480n L=1u
M10 net9 net9 gnd! gnd! NMOS W=2.88u L=360n
M102 net8 net8 vdd! vdd! PMOS w=0.8u l=0.18u
M14 net14 net15 net11 gnd! NMOS W=360n L=360n
M15 net12 net12 net11 gnd! NMOS W=3.84u L=130n
M16 net15 net15 net14 gnd! NMOS W=1.44u L=500n
M17 net13 net13 gnd! gnd! NMOS W=360n l=0.5u
M18 net10 net14 gnd! gnd! NMOS W=360n L=250n
M20 net15 net10 vdd! vdd! PMOS w=2e-6 L=180n
M21 net13 net10 vdd! vdd! PMOS W=3.84u L=720n
M22 net10 net10 vdd! vdd! PMOS W=480n l=0.18u
C100 net8 gnd! 100p
R100 net12 net1 17
.end
