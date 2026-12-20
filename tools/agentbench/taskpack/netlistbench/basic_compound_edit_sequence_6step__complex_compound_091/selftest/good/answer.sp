* complex_compound_091
* source_path=corpus/db/complex/2498.sp
M0 VSS VREF1 net12 net22 PMOS W=360n L=360n
M1 net29 net38 net12 net22 PMOS W=720n L=1u
M2 net12 VB1 netq netq PMOS W=480n L=1u
M3 net16 VB3 net25 netq PMOS W=480n L=180n
M4 net8 VB3 net24 netq PMOS W=720n L=130n
M5 net25 net16 netq netq PMOS W=960n L=250n
M6 net24 net16 netq netq PMOS W=960n L=1u
M7 net29 VB2 VSS VSS NMOS W=960n L=1u
M8 net28 VB2 VSS VSS NMOS W=1.44u L=500n
M9 net16 net1003 net29 VSS NMOS W=3.84u L=180n
M100 net8 net1003 net28 VSS NMOS w=4u l=2.4e-7
M11 net9 net1003 VSS VSS NMOS W=720n L=720n
M12 net1003 net1003 net9 VSS NMOS W=480n L=360n
M13 net1003 net1006 netq netq PMOS W=1.44u L=720n
R0 net1006 VSS 33k
M14 net1006 net1006 netq netq PMOS W=2.88u L=250n
M15 VOUT1 net36 netq netq PMOS W=2.88u L=500n
M16 net36 net34 netq netq PMOS W=3.84u L=130n
M17 net34 net34 netq netq PMOS W=7.68u L=250n
M18 net26 net26 netq netq PMOS W=960n L=1u
M19 net20 net20 netq netq PMOS W=360n L=180n
M20 net17 net20 netq netq PMOS W=960n L=180n
M21 net11 VB4 netq netq PMOS W=2.88u L=500n
M22 net36 net11 VSS VSS NMOS W=720n L=250n
M23 net34 net8 VSS VSS NMOS w=1u L=130n
M24 net25 VB5 VSS VSS NMOS W=720n L=1u
M25 net20 VB6 net25 VSS NMOS W=360n L=250n
M26 net26 net17 net25 VSS NMOS W=1.44u L=250n
M28 net11 net11 VSS VSS NMOS W=2.88u L=180n
M29 net11 net8 VSS VSS NMOS W=7.68u L=1u
C0 VOUT1 net38 2p
C1 VOUT1 net8 5p
C2 net8 net17 500f
R1 net38 VSS 27k
R2 VOUT1 net38 39k
L100 VB3 net25 47n
.end
