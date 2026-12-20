* medium_compound_019
* source_path=corpus/db/medium/1136.sp
M1 net18 net5 neth VDD PMOS W=7.68u L=360n
M0 net5 net18 VDD VDD PMOS W=1.92u L=1u
L0 neth net18 6.8n
C3 IB1 net18 200f
C2 net18 net7 2p
C1 net5 net13 50f
C0 net18 net5 50f
M2 net7 net7 IB1 VSS NMOS W=720n L=180n
R1 neth net13 270
R0 net7 neth 180
I100 net13 IB1 DC 5e-5
V100 net18 VSS DC 0.9
V101 net5 net7 DC 0.9
C100 VSS IB1 3p
R100 net13 net18 10k
C101 net13 IB1 0.4p
.end
