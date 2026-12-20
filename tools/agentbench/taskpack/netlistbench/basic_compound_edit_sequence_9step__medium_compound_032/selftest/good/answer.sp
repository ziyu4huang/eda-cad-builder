* medium_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=720n
M100 net1 net2 gnd! gnd! NMOS w=4u l=2.4e-7
M2 net2 net2 gnd! gnd! NMOS W=5.76u L=500n
M3 net0 net3 vdd! vdd! PMOS W=7.68u L=500n
M4 net4 net3 vdd! vdd! PMOS W=5.76u L=180n
M102 net1 net5 net4 net6 PMOS w=0.35u l=0.24u
M6 net2 net7 net4 net6 PMOS W=1.92u L=250n
M7 net8 net8 gnd! gnd! NMOS w=0.0000005 L=180n
M103 net3 net9 gnd! gnd! PMOS w=0.35u l=0.18u
M101 net9 net9 gnd! gnd! PMOS w=0.5u l=0.5u
M11 net3 net3 vdd! vdd! PMOS W=5.76u L=500n
M12 net9 net10 vdd! net5 PMOS W=3.84u L=360n
M13 net10 net11 gnd! gnd! NMOS W=2.88u L=250n
M14 net11 net11 gnd! gnd! NMOS W=3.84u L=720n
M15 net10 net10 vdd! vdd! PMOS W=7.68u L=250n
M16 net11 net10 vdd! vdd! PMOS W=2.88u L=250n
L100 net4 net5 1n
C100 net9 net4 0.4p
.end
