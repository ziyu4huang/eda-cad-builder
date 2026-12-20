* medium_compound_003
* source_path=corpus/db/medium/1163.sp
M3 net12 net7 VDD VDD PMOS W=2.88u L=1u
M0 net16 net8 VDD VDD PMOS W=2.88u L=720n
L7 net10 net7 68n
L6 net12 net10 22n
L5 net6 net7 10n
L4 net15 net6 1n
L2 net13 net10 100n
L0 net16 net6 22n
C7 net7 VSS 10p
V100 net12 VSS 0.6
C5 net7 VSS 20f
C4 net15 VSS 10p
C3 net8 VSS 20f
C2 net13 VSS 10f
C1 net8 VSS 50f
C0 net16 VSS 1p
M2 net15 net7 VSS VSS NMOS W=5.76u L=130n
M1 net13 net8 VSS VSS NMOS W=1.44u l=0.5u
M100 net8 VDD VDD VDD PMOS w=4u l=2.4e-7
R100 net13 net15 17
I100 net8 net10 DC 5e-5
M101 net16 net15 net7 VDD PMOS w=1u l=2.4e-7
V101 VDD net10 DC 1.8
.end
