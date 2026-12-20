* simple_rename_propagation_003
* source_path=corpus/db/simple/749.sp
C1 net4 net3 100f
C0 VOUT1 VSS 10p
M3 net3 VCONT2 VIN1 VSS NMOS W=360n L=180n
M2 VOUT1 VCONT3 net4 VSS NMOS W=720n L=180n
M1 VOUT1 net4 VSS VSS NMOS W=2.88u L=1u
M0 net3 VCONT1 VSS VSS NMOS W=5.76u L=1u
M5 VOUT1 net4 VDD VDD PMOS W=360n L=250n
.end
