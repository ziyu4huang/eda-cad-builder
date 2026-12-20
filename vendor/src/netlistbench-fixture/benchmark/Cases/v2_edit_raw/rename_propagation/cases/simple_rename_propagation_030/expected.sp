* simple_rename_propagation_030
* source_path=corpus/db/simple/82.sp
R1 VDD neth 2.7k
R0 VDD VOUT1 82k
M0 net34 VIN2 IB1 VSS NMOS W=360n L=180n
M4 VOUT1 VCONT2 net34 VSS NMOS W=360n L=360n
M3 neth VCONT1 net34 VSS NMOS W=1.44u L=1u
M2 neth VCONT2 net28 VSS NMOS W=1.92u L=130n
M1 VOUT1 VCONT1 net28 VSS NMOS W=1.92u L=180n
M5 net28 VIN1 IB1 VSS NMOS W=2.88u L=250n
.end
