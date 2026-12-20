* medium_equivalence_pos_015
* source_path=corpus/db/medium/473.sp
L0 VDD VOUT1 3.3n
L1 net9 VSS 6.8n
C3 VOUT1 VSS 200f
C2 net9 VSS 50f
C1 IB1 VSS 20f
R2 VDD VOUT1 100
R0 VIN1 net9 27k
M1 IB1 IB1 VSS VSS NMOS W=1.44u L=500n
M2 VOUT1 VDD net016 VSS NMOS W=360n L=1u
M0 net016 IB1 net9 VSS NMOS W=360n L=1u
.end
