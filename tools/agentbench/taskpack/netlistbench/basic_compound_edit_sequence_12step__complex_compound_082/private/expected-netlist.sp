* complex_compound_082
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pnmos_cr16_1_flat.sp
M0 net0 net1 vdd! net9 PMOS W=5.76u L=180n
M1 net2 net11 vdd! vdd! PMOS W=720n L=1u
M2 ctrl_41fdb5 net3 vdd! vdd! PMOS W=720n L=180n
M101 net4 net2 vdd! vdd! PMOS w=4u l=0.24u
M4 net0 net5 neta neta NMOS W=5.76u L=250n
M5 net2 net6 net7 0 NMOS W=2.88u L=720n
M6 net1 net8 net7 neta NMOS W=960n L=500n
M7 net7 net5 neta neta NMOS W=360n L=250n
M8 net4 net5 neta neta NMOS W=960n L=180n
M10 net3 net9 neta neta NMOS W=960n L=180n
M11 net9 net9 neta neta NMOS W=5.76u L=500n
M100 net5 net3 vdd! vdd! PMOS w=8u l=2.4e-7
M15 net10 net10 net11 ctrl_07581d PMOS W=7.68u L=1u
C100 net9 net6 3p
.end
