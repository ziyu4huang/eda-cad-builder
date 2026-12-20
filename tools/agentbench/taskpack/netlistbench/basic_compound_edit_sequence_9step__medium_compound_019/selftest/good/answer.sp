* medium_compound_019
* source_path=corpus/db/medium/1136.sp
M1 net18 VDD VDD VDD PMOS W=7.68u L=360n
M100 net5 net18 VDD VDD NMOS w=2e-6 l=0.18u
L0 net5 net7 6.8n
V100 net18 net7 0.6
C1 net5 net13 50f
C0 net18 net5 50f
M3 net18 net13 IB1 VSS NMOS W=3.84u L=360n
M2 net5 net7 IB1 ctrl_f33f4a NMOS W=720n L=180n
L100 net7 VB1 10n
R100 net13 VB1 1k
.end
