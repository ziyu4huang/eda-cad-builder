* simple_equivalence_pos_001
* source_path=corpus/db/simple/322.sp
M3 VOUT1 net017 IB1 VSS NMOS W=360n L=130n
M1 net015 VIN1 IB1 VSS NMOS W=3.84u L=130n
M10 net015 net015 VDD VDD PMOS W=360n L=180n
M11 VOUT1 net015 VDD VDD PMOS W=1.92u L=180n
C2 VOUT1 net017 50f
C1 net017 VSS 5p
.end
