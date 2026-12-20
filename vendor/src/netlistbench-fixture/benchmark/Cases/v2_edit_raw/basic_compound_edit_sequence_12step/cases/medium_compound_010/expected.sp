* medium_compound_010
* source_path=corpus/db/medium/2092.sp
M0 VOUT1 net38 VSS VSS NMOS W=3.84u L=250n
M2 net35 net35 VSS VSS NMOS W=2.88u l=0.00000018
M3 VOUT1 netf VDD VDD PMOS W=720n L=1u
M4 net33 netf VDD VDD PMOS W=5.76u L=250n
M5 net38 VDD net33 net39 PMOS W=720n L=720n
M6 net35 ctrl_57bf73 net33 net39 PMOS W=7.68u L=130n
C0 net33 net38 10f
M7 netf net1007 VSS VSS NMOS W=1.44u L=180n
M8 netf netf VDD VDD PMOS W=1.92u L=500n
M11 net1007 net33 VDD VDD PMOS W=7.68u L=1u
L101 VDD net10 2n
L100 VSS ctrl_57bf73 47n
.end
