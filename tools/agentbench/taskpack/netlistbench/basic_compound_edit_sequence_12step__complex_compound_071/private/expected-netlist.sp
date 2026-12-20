* complex_compound_071
* source_path=corpus/db/complex/align_fully_differential_gain_boosting_LG_pnmos_cr3_2_flat.sp
M0 net0 netg net2 gnd! NMOS W=2.88u L=360n
M101 net3 net4 net5 gnd! NMOS w=2e-6 l=0.5u
M2 net2 net6 net7 gnd! NMOS W=360n L=130n
M3 net5 net8 net7 gnd! NMOS W=1.44u l=0.24u
M4 net7 net9 gnd! gnd! NMOS W=1.92u l=0.00000024
M5 net0 net10 net11 vdd PMOS W=2.88u L=720n
M103 net3 net12 net13 vdd NMOS w=1u l=2.4e-7
M7 net11 net23 vdd! vdd! PMOS W=960n L=130n
M102 net13 net14 vdd! vdd! PMOS w=8u l=0.18u
M9 net10 net15 vdd! vdd! PMOS W=3.84u L=250n
M10 net12 net15 vdd! vdd! PMOS w=1e-6 L=360n
M11 net16 net17 gnd! gnd! NMOS W=360n L=1u
M12 net10 net11 net16 gnd! NMOS W=7.68u L=500n
M13 net12 net13 net16 gnd! NMOS W=1.92u L=360n
M14 net4 net18 vdd! vdd! PMOS W=1.92u L=360n
M15 netg net18 vdd! vdd! PMOS W=5.76u L=180n
M16 net19 net20 gnd! gnd! NMOS W=720n L=180n
M17 net4 net5 net19 gnd! NMOS W=960n L=1u
M18 netg net2 net19 gnd! NMOS W=1.44u L=720n
M19 net9 net9 gnd! gnd! NMOS W=360n L=1u
M21 net21 net21 gnd! gnd! NMOS W=1.44u L=360n
M22 net9 net14 vdd! vdd! PMOS W=960n L=1u
M23 net14 net14 vdd! vdd! PMOS W=7.68u L=130n
M24 net21 net22 vdd! vdd! PMOS W=3.84u L=1u
M25 net22 net22 vdd! vdd! PMOS W=480n L=130n
M26 net23 net22 vdd! vdd! PMOS W=360n L=360n
M27 net23 net23 gnd! gnd! NMOS W=720n L=130n
M28 net22 net23 net24 gnd! NMOS W=3.84u L=1u
R100 net15 net4 4.7k
M100 net22 net11 net16 vdd! PMOS w=4u l=2.4e-7
L100 net12 gnd! 1n
.end
