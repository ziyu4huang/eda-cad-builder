* medium_compound_053
* source_path=corpus/db/medium/1853.sp
M0 VOUT1 net17 VDD VDD PMOS W=1.44u L=360n
M1 net17 net17 VDD VDD PMOS W=3.84u L=720n
M2 net9 VIN2 net13 net22 PMOS w=1e-6 L=130n
M3 net15 VIN1 net13 net22 PMOS W=1.92u L=130n
M4 net13 net1004 VDD VDD PMOS W=3.84u L=250n
M5 VOUT1 net9 netq netq NMOS W=1.92u L=500n
M6 net17 net15 netq netq NMOS W=1.44u L=180n
M7 net9 net9 netq netq NMOS W=960n L=500n
M8 net15 net15 netq netq NMOS W=480n L=180n
M9 VB1 VB1 netq netq NMOS W=7.68u L=1u
M10 net1004 net1007 netq netq NMOS W=1.92u L=720n
M11 VB1 net1004 VDD VDD PMOS W=960n L=500n
M12 net1004 net1004 VDD VDD PMOS W=960n L=500n
R0 net1007 netq 39k
M13 VB2 net12 net1007 netq NMOS W=360n L=250n
M14 net12 net1007 netq netq NMOS W=960n L=500n
M15 VB2 VB2 VDD VDD PMOS W=720n L=130n
M16 net12 VB2 VDD VDD PMOS W=3.84u L=500n
C100 VDD VIN2 100p
.end
