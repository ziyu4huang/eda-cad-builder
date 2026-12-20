* medium_compound_044
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n L=720n
M1 netf net3 net4 gnd! NMOS W=720n L=720n
M102 net5 net6 net4 gnd! NMOS w=0.8u l=0.35u
M3 net4 net1 gnd! gnd! NMOS W=2.88u l=0.35u
M4 netf net5 vdd! vdd! PMOS W=720n L=130n
M5 net5 net5 vdd! vdd! PMOS w=0.0000005 L=720n
M6 net0 netf vdd! vdd! PMOS W=3.84u L=500n
M7 net7 net1 gnd! gnd! NMOS W=7.68u L=500n
M100 net7 net7 vdd! vdd! NMOS w=0.8u l=0.24u
M103 net1 net8 vdd! vdd! NMOS w=2e-6 l=0.35u
M12 net9 net10 gnd! gnd! NMOS W=960n l=0.5u
M13 net10 net11 gnd! gnd! NMOS W=7.68u L=720n
M14 net11 net11 gnd! gnd! NMOS W=960n L=360n
M15 net8 net8 vdd! vdd! PMOS W=1.44u L=500n
M16 net9 net8 vdd! gnd! PMOS W=480n L=1u
M101 net11 net8 vdd! vdd! PMOS w=4u l=0.5u
C100 net5 net10 0.4p
.end
