* medium_compound_003
* source_path=corpus/db/medium/1163.sp
M3 net12 net7 VDD VDD PMOS W=2.88u L=1u
M0 netr net8 VDD VDD PMOS W=2.88u L=720n
L7 net10 net7 68n
L6 net12 net10 22n
L5 net6 net12 10n
L4 net15 net6 1n
L3 net10 net8 22n
L2 net13 net10 100n
L1 net6 net8 33n
L0 netr net6 22n
C6 net12 VSS 50f
C5 net7 VSS 20f
C4 net15 VSS 1p
C3 net8 VSS 20f
C2 net13 VSS 10f
L100 net8 VSS 2n
C0 netr VSS 1p
M2 net15 net7 VSS VSS NMOS W=5.76u L=130n
M1 net13 net8 VSS VSS NMOS W=1.44u L=500n
L101 net12 net15 10n
.end
