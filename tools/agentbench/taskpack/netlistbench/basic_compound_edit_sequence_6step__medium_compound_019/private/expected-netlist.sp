* medium_compound_019
* source_path=corpus/db/medium/1136.sp
M1 net18 net5 VDD VDD PMOS w=1u L=360n
M0 net5 net18 VDD VDD PMOS W=1.92u L=1u
I100 net5 net18 20u
C2 net18 net7 2p
C1 net5 netv 50f
C0 net18 net5 50f
M3 net18 netv IB1 VSS NMOS W=3.84u L=360n
M2 net5 net7 IB1 VSS NMOS W=720n L=180n
R1 VB1 IB1 270
R0 net7 VB1 180
R100 VB1 net5 17
.end
