* complex_compound_072
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr5_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=3.84u L=130n
M1 net1 net0 gnd! gnd! NMOS W=3.84u L=180n
M2 net2 net3 net4 gnd! NMOS W=1.92u L=360n
M3 net5 net6 net4 gnd! NMOS W=1.44u L=250n
M5 net0 net5 vdd! vdd! PMOS W=5.76u l=0.35u
M100 net1 net2 vdd! vdd! PMOS w=0.5u l=2.4e-7
M7 net4 net2 vdd! vdd! PMOS W=960n L=250n
M8 net5 net5 vdd! vdd! PMOS W=3.84u L=250n
M102 net7 net7 gnd! gnd! PMOS w=1u l=0.35u
M10 net8 net9 gnd! gnd! NMOS W=720n L=360n
M11 net9 net9 gnd! gnd! NMOS W=960n L=720n
M12 net7 net8 vdd! vdd! PMOS W=720n L=250n
M13 net8 net8 vdd! vdd! PMOS W=5.76u L=250n
M14 net9 net10 vdd! vdd! PMOS W=480n l=0.35u
M101 net11 net11 gnd! gnd! PMOS w=8u l=0.18u
M16 net12 net6 gnd! gnd! NMOS W=5.76u L=360n
M17 net10 netc net12 gnd! NMOS W=480n L=720n
M18 netc netc gnd! gnd! NMOS W=7.68u L=500n
M19 net11 net10 vdd! vdd! PMOS W=480n l=3.5e-7
M20 net10 net10 vdd! vdd! PMOS W=7.68u L=720n
M21 netc net10 vdd! vdd! PMOS W=7.68u L=180n
M103 net4 net10 gnd! 0 NMOS w=0.5u l=2.4e-7
V100 net12 net4 DC 0.9
.end
