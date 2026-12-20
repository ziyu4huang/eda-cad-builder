* simple_device_replace_030
* source_path=corpus/db/simple/839.sp
M5 IOUT1 IIN1 net16 VSS NMOS W=1.92u L=180n
M4 net16 IIN2 VSS VSS NMOS W=3.84u L=720n
M100 net17 IIN2 VSS VSS PMOS w=2e-6 l=0.5u
M2 net18 IIN1 VSS VSS NMOS W=5.76u L=360n
M1 IIN2 IIN1 net17 VSS NMOS W=5.76u L=1u
M0 IIN1 IIN1 net18 VSS NMOS W=1.44u L=130n
.end
