* medium_parameter_edit_050
* source_path=corpus/db/medium/1136.sp
M1 net18 net5 VDD VDD PMOS W=7.68u L=360n
M0 net5 net18 VDD VDD PMOS W=1.92u L=1u
L0 net5 net18 6.8n
C3 IB1 VSS 200f
C2 net18 net7 2p
C1 net5 net13 50f
C0 net18 net5 50f
M3 net18 net13 IB1 VSS NMOS W=3.84u L=360n
M2 net5 net7 IB1 VSS NMOS W=720n L=180n
R1 VB1 net13 270
R0 net7 VB1 1e+4
.end
