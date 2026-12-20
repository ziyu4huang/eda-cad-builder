* complex_compound_076
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pmos_l1_cr14_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=5.76u L=720n
M103 net3 net4 net5 gnd! NMOS w=2e-6 l=0.35u
M2 net2 net6 net7 gnd! NMOS W=2.88u L=180n
M3 net5 net8 net7 gnd! NMOS W=3.84u L=130n
M4 net7 net9 gnd! gnd! NMOS W=720n L=1u
M5 net0 net10 net22 vdd PMOS W=7.68u L=180n
M6 net3 net12 net13 vdd PMOS W=1.44u L=180n
M7 net11 net14 vdd! vdd! PMOS W=7.68u L=250n
M8 net13 net14 vdd! vdd! PMOS W=1.44u L=720n
M9 net10 netf vdd! vdd! PMOS W=720n L=360n
M10 net12 netf vdd! vdd! PMOS W=960n L=130n
M11 net16 net17 gnd! gnd! NMOS W=5.76u L=500n
M12 net10 net11 net16 gnd! NMOS W=480n L=180n
M13 net12 net13 net16 gnd! NMOS W=7.68u L=1u
M14 net4 net18 vdd! vdd! PMOS W=3.84u L=360n
M101 net1 net18 vdd! vdd! NMOS w=8u l=0.24u
M17 net4 net5 net19 gnd! NMOS W=5.76u L=1u
M18 net1 net2 net19 gnd! NMOS W=1.92u L=720n
M19 net14 net9 gnd! net12 NMOS W=360n L=130n
M20 net9 net9 gnd! gnd! NMOS W=7.68u L=500n
M21 net14 net14 vdd! vdd! PMOS W=360n L=360n
M22 net9 net21 vdd! vdd! PMOS w=0.0000005 L=720n
M23 net21 net22 gnd! gnd! NMOS W=1.92u L=1u
M24 net23 net22 gnd! gnd! NMOS W=1.44u L=500n
M25 net21 net21 vdd! vdd! PMOS W=1.92u L=500n
M26 net22 net21 vdd! vdd! PMOS W=1.44u L=250n
M100 net17 net23 net14 vdd! PMOS w=4u l=2.4e-7
M102 net14 vdd! net19 vdd! PMOS w=1u l=2.4e-7
.end
