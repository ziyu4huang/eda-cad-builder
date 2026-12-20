* complex_compound_089
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n L=500n
M1 net1 net2 gnd! gnd! NMOS W=720n L=720n
M2 net2 net2 gnd! gnd! NMOS W=7.68u L=1u
M3 net0 netp vdd! vdd! PMOS W=720n L=360n
M4 net4 netp vdd! vdd! PMOS W=360n L=250n
M5 net1 net5 net4 net6 PMOS W=7.68u L=720n
M6 net2 net7 net4 net6 PMOS W=360n L=130n
M7 netp net8 gnd! gnd! NMOS W=5.76u L=130n
M8 net8 net8 gnd! gnd! NMOS W=5.76u L=360n
M9 netp netp vdd! vdd! PMOS W=720n L=1u
M10 net8 net9 vdd! vdd! PMOS W=1.92u L=250n
M11 net10 net11 net12 gnd! NMOS W=3.84u L=360n
M12 net13 netb net10 gnd! NMOS W=480n L=500n
M13 net11 net11 net10 gnd! NMOS w=4u L=360n
M14 netb netb net13 gnd! NMOS W=480n L=360n
M16 net9 net13 gnd! gnd! NMOS W=7.68u L=1u
M17 net11 net9 vdd! vdd! PMOS W=480n L=500n
M18 netb net9 vdd! vdd! PMOS W=7.68u L=180n
M19 net12 net9 vdd! vdd! PMOS W=7.68u L=130n
M20 net9 net9 vdd! vdd! PMOS w=1e-6 L=360n
M100 net13 net13 gnd! vdd! PMOS w=4u l=0.18u
R100 net8 net5 2e4
R101 net5 net0 17
I100 net10 gnd! DC 20u
.end
