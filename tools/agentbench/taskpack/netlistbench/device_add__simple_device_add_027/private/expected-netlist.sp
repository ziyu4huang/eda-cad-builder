* simple_device_add_027
* source_path=corpus/db/simple/960.sp
M0 VOUT1 net11 VDD VDD PMOS W=5.76u L=500n
M1 VOUT1 net11 VSS VSS NMOS W=2.88u L=180n
R2 VOUT1 VSS 560
R1 net11 VIN1 470
R0 VOUT1 net11 2.7k
C0 VOUT1 VSS 2p
R100 net11 VIN1 4.7k
.end
