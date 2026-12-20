* medium_compound_003
* source_path=corpus/db/medium/1163.sp
M3 net12 net7 VDD VDD PMOS W=2.88u l=0.0000005
M0 net16 net8 VDD VDD PMOS w=4e-6 L=720n
L6 net12 net10 22n
L5 net6 net7 10n
L4 net15 net6 1n
L3 net10 net8 22n
L2 net13 net10 100n
L1 net6 net8 33n
L0 net16 net6 22n
C6 net12 VSS 50f
C5 net7 VSS 20f
C100 net8 VSS 2p
C0 net16 VSS 0.8p
M100 net13 net8 VSS VSS NMOS w=2e-6 l=0.24u
V100 VSS net10 DC 0.9
C101 net10 net12 0.4p
V101 net7 net12 DC 0.9
C102 net12 net7 3p
.end
