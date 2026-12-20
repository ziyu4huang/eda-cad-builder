* medium_compound_044
* source_path=corpus/db/medium/align_single_ended_miller_compensated_LG_pmos_l1_cr6_3_flat.sp
M0 net0 net1 net2 gnd! NMOS W=480n L=720n
M1 net2 net3 netx gnd! NMOS W=720n L=720n
M2 net5 net6 netx gnd! NMOS W=1.44u L=500n
M3 netx net1 gnd! gnd! NMOS W=2.88u L=500n
M4 net2 net5 vdd! vdd! PMOS W=720n l=0.24u
M5 net5 net5 vdd! vdd! PMOS W=480n L=720n
M6 net0 net2 vdd! vdd! PMOS w=0.000004 L=500n
M7 net7 net1 gnd! gnd! NMOS W=7.68u L=500n
M100 net1 net1 gnd! gnd! PMOS w=2e-6 l=0.18u
M9 net7 net7 vdd! vdd! PMOS W=1.44u L=360n
M10 net1 net8 vdd! vdd! PMOS W=720n L=130n
M11 net8 net9 net10 gnd! NMOS W=2.88u l=0.00000035
M12 net9 net10 gnd! gnd! NMOS W=960n L=500n
M13 net10 net11 gnd! gnd! NMOS W=7.68u L=720n
M101 net11 net11 gnd! gnd! NMOS w=2e-6 l=2.4e-7
M15 net8 net8 vdd! vdd! PMOS W=1.44u L=500n
M16 net9 net8 vdd! net2 PMOS W=480n L=1u
M102 net11 net9 net8 vdd! PMOS w=2e-6 l=0.18u
M103 net5 net8 net5 gnd! NMOS w=2e-6 l=0.18u
V100 gnd! net9 DC 1.2
M104 gnd! vdd! net6 vdd! PMOS w=1u l=2.4e-7
L100 net5 net10 47n
V101 net9 net10 DC 1.2
.end
