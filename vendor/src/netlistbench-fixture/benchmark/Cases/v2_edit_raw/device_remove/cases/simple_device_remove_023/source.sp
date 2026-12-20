* simple_device_remove_023
* source_path=corpus/db/simple/945.sp
M2 IOUT1 net39 VDD VDD PMOS W=5.76u L=1u
M0 net39 net39 VDD VDD PMOS W=5.76u L=1u
M1 net34 net39 VDD VDD PMOS W=5.76u L=130n
D0 net38 VSS DIODE
R0 net37 VSS 120
M4 IIN1 net34 net38 VSS NMOS W=360n L=250n
M3 net34 net34 net37 VSS NMOS W=360n L=1u
M6 net39 IIN1 VSS VSS NMOS W=960n L=130n
.end
