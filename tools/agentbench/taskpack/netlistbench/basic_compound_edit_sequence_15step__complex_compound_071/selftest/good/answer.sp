* complex_compound_071
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr3_2_flat.sp
M0 net0 net1 net2 gnd! NMOS W=2.88u L=360n
M1 net3 net4 net10 gnd! NMOS W=1.44u L=180n
M2 net2 net6 net7 gnd! NMOS W=360n L=130n
M3 net5 net8 net7 gnd! NMOS W=1.44u L=720n
M4 net7 net9 gnd! gnd! NMOS W=1.92u L=130n
M105 net0 net10 net11 vdd NMOS w=0.8u l=0.24u
M100 net3 net12 net13 vdd NMOS w=0.8u l=2.4e-7
M7 net11 net14 vdd! vdd! PMOS W=960n L=130n
M8 net13 net14 vdd! vdd! PMOS W=720n L=360n
M9 net10 net15 vdd! vdd! PMOS W=3.84u L=250n
M10 net12 net15 vdd! vdd! PMOS W=3.84u L=360n
M11 net16 net17 gnd! gnd! NMOS W=360n L=1u
M12 net2 net11 net16 gnd! NMOS W=7.68u L=500n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=360n
M14 net4 net18 vdd! vdd! PMOS W=1.92u L=360n
M104 net1 net18 vdd! vdd! PMOS w=0.5u l=2.4e-7
M16 net19 net20 gnd! gnd! NMOS W=720n L=180n
M17 net4 net5 net19 gnd! NMOS w=5e-7 L=1u
M102 net1 net2 net19 gnd! NMOS w=8u l=0.35u
M101 net9 net9 gnd! gnd! PMOS w=0.8u l=0.24u
M20 net14 net21 gnd! gnd! NMOS W=480n L=250n
M21 net21 net21 gnd! gnd! NMOS W=1.44u L=360n
M22 net9 net14 vdd! vdd! PMOS W=960n L=1u
M23 net14 net14 vdd! vdd! PMOS W=7.68u L=130n
M25 net22 net22 vdd! vdd! PMOS W=480n L=130n
M26 net23 net22 vdd! net18 PMOS W=360n L=360n
M27 net23 net23 gnd! gnd! NMOS W=720n L=130n
M28 net22 net23 net24 gnd! NMOS W=3.84u L=1u
V100 net16 vdd DC 0.9
C100 net14 net7 2e-12
M103 vdd net16 net19 0 NMOS w=4u l=2.4e-7
L100 vdd net5 100n
V101 net13 net15 DC 1.2
.end
