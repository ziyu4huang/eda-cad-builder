* simple_equivalence_neg_004
* source_path=corpus/db/simple/480.sp
L0 VDD VOUT1 2n
R0 VIN1 net8 1.5k
R1 VDD VOUT1 10k
M0 VOUT1 VB1 net8 VSS NMOS W=7.68u L=1u
M1 VOUT1 VB3 VDD VDD PMOS W=360n L=180n
M2 VOUT1 VB2 VDD VDD PMOS W=480n L=500n
.end
