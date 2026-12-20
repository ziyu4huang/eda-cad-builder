* simple_device_remove_019
* source_path=corpus/db/simple/589.sp
C0 net19 VSS 200f
R1 net17 VOUT1 5.6k
R0 net19 VOUT1 1.2k
L0 VDD VOUT1 3.3n
M2 net17 net17 net19 VSS NMOS W=7.68u L=180n
M1 VOUT1 net19 net23 VSS NMOS W=7.68u L=180n
M0 net23 VIN1 VSS VSS NMOS W=5.76u L=720n
.end
