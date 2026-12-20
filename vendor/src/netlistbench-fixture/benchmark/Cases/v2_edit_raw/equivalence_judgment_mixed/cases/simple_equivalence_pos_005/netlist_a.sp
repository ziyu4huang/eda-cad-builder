* simple_equivalence_pos_005
* source_path=corpus/db/simple/735.sp
M2 net013 net015 IB1 VSS NMOS W=960n L=360n
M3 net2 VREF1 IB1 VSS NMOS W=3.84u L=250n
M5 IB2 net2 VDD VDD PMOS W=7.68u L=250n
M4 net015 net2 VDD VDD PMOS W=1.92u L=500n
M1 net013 net013 VDD VDD PMOS W=360n L=360n
M0 net2 net013 VDD VDD PMOS W=7.68u L=500n
R0 net015 VSS 10k
.end
