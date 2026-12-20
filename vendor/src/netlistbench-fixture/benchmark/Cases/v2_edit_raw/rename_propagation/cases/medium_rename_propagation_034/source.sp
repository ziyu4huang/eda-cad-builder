* medium_rename_propagation_034
* source_path=corpus/db/medium/1115.sp
M3 VOUT1 net14 VDD VDD PMOS W=7.68u L=1u
M2 net14 net8 VDD VDD PMOS W=2.88u L=720n
M1 net8 net14 VDD VDD PMOS W=960n L=130n
M0 VOUT2 net8 VDD VDD PMOS W=3.84u L=720n
M7 VOUT1 net14 VSS VSS NMOS W=7.68u L=500n
M6 net14 net8 VSS VSS NMOS W=480n L=130n
M5 net8 net14 VSS VSS NMOS W=3.84u L=180n
M4 VOUT2 net8 VSS VSS NMOS W=1.44u L=1u
L0 net14 net8 3.3n
C3 net8 net16 50f
C2 net16 VB1 500f
C1 net15 VB1 50f
C0 net14 net15 5p
R1 net16 VSS 560
R0 net15 VSS 120
.end
