* medium_compound_044
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n l=0.00000024
M1 net2 net3 nety gnd! NMOS W=720n L=720n
M2 net5 net6 nety gnd! NMOS W=1.44u L=500n
M3 nety net1 gnd! gnd! NMOS W=2.88u L=500n
M4 net2 net5 netn netn PMOS W=720n L=130n
M5 net5 net5 netn netn PMOS W=480n L=720n
M6 net0 net2 netn netn PMOS W=3.84u L=500n
M101 net7 net1 gnd! gnd! PMOS w=8u l=2.4e-7
M9 net7 net7 netn netn PMOS W=1.44u L=360n
M10 net1 net8 netn netn PMOS W=720n L=130n
M11 net8 net9 net10 gnd! NMOS W=2.88u L=250n
M12 net9 net10 gnd! gnd! NMOS w=2e-6 L=500n
M102 net10 net11 gnd! gnd! PMOS w=8u l=0.24u
M15 net8 net8 netn netn PMOS W=1.44u L=500n
M16 net9 net8 netn netn PMOS W=480n L=1u
M17 net11 net8 netn netn PMOS W=1.92u L=250n
M100 gnd! gnd! netn gnd! NMOS w=4u l=0.18u
.end
