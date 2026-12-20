* medium_equivalence_neg_022
* source_path=corpus/db/medium/595.sp
R3 VDD VOUT1 39k
R2 net30 net32 1k
R1 net30 net25 2.7k
R0 VIN1 net33 560
C2 net32 VOUT1 10f
C0 VSS IB1 2p
C1 net33 net30 1p
M2 VSS net25 VOUT1 VOUT1 PMOS W=480n L=180n
M1 net25 net30 IB1 IIN1 PMOS W=720n L=130n
M0 net25 net30 VSS VSS NMOS W=7.68u L=1u
.end
