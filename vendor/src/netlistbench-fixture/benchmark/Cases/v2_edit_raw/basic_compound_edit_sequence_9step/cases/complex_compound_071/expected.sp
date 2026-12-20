* complex_compound_071
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr3_2_flat.sp
M0 net0 net1 netc gnd! NMOS W=2.88u L=360n
M1 net3 net4 net5 gnd! NMOS w=0.000004 L=180n
M2 netc net6 net7 gnd! NMOS W=360n L=130n
M3 net5 net8 net7 gnd! NMOS W=1.44u L=720n
M4 net7 net9 gnd! gnd! NMOS W=1.92u L=130n
M5 net0 net10 net11 vdd PMOS W=2.88u L=720n
M6 net3 net12 net13 vdd PMOS W=1.92u L=500n
M7 net11 net14 vdd! vdd! PMOS W=960n L=130n
M8 net13 net14 vdd! vdd! PMOS W=720n L=360n
M9 net10 net15 vdd! vdd! PMOS W=3.84u L=250n
M10 net12 net15 vdd! vdd! PMOS W=3.84u L=360n
M11 net16 net17 gnd! gnd! NMOS W=360n L=1u
M12 net10 net11 net16 ctrl_d2083b NMOS W=7.68u L=500n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=360n
M14 net4 net18 vdd! vdd! PMOS W=1.92u L=360n
M101 net1 net18 vdd! vdd! PMOS w=1u l=0.35u
M16 net19 net20 gnd! gnd! NMOS W=720n L=180n
M17 net4 net5 net19 gnd! NMOS W=960n L=1u
M18 net1 netc net19 gnd! NMOS W=1.44u L=720n
M19 net9 net9 gnd! gnd! NMOS W=360n L=1u
M20 net14 net21 gnd! gnd! NMOS W=480n L=250n
M21 net21 net21 gnd! gnd! NMOS W=1.44u L=360n
M22 net9 net14 vdd! vdd! PMOS W=960n L=1u
M23 net14 net14 vdd! vdd! PMOS W=7.68u L=130n
M24 net21 net22 vdd! vdd! PMOS W=3.84u L=1u
M25 net22 ctrl_b6d801 vdd! vdd! PMOS W=480n L=130n
M26 net23 net22 vdd! vdd! PMOS W=360n L=360n
M27 net23 net23 gnd! gnd! NMOS W=720n L=130n
M28 net22 net23 net24 gnd! NMOS w=1e-6 L=1u
I100 net13 net20 DC 35u
V100 net15 net8 DC 0.9
M100 net24 net3 net17 gnd! NMOS w=1u l=2.4e-7
.end
