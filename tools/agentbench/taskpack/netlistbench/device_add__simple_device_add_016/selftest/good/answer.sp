* simple_device_add_016
* source_path=corpus/db/simple/231.sp
R0 VOUT1 VDD 1k
C2 net08 VSS 10p
C1 VSS net08 100f
M0 VIN1 net08 VSS VSS NMOS W=1.44u L=720n
M1 VOUT1 VB1 VIN1 VSS NMOS W=7.68u L=500n
V100 net08 VB1 DC 0.6
.end
