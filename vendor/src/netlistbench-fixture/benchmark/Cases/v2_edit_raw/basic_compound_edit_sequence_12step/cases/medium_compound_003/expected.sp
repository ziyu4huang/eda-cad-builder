* medium_compound_003
* source_path=corpus/db/medium/1163.sp
M3 net12 netp VDD VDD PMOS W=2.88u L=1u
M100 net16 net8 VDD VDD NMOS w=2e-6 l=2.4e-7
L7 net10 netp 68n
L6 net12 net10 22n
L5 net6 netp 10n
L4 net15 net6 1n
L101 net10 net8 47n
L2 VDD net10 100n
V101 net6 net8 0.6
L0 net16 net6 22n
C7 netp VSS 10p
C6 net12 VSS 50f
C5 netp VSS 20f
L100 net8 VSS 1n
C2 ctrl_6f8362 VSS 10f
C1 net8 VSS 2e-12
C0 net16 VSS 1p
M2 net15 netp VSS VSS NMOS W=5.76u L=130n
M1 net10 net8 VSS VSS NMOS W=1.44u L=500n
R100 net6 0 2e4
V100 net13 VDD DC 0.6
.end
