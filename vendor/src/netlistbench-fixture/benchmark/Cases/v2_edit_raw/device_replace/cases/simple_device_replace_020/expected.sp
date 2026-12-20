* simple_device_replace_020
* source_path=corpus/db/simple/661.sp
M5 VDD IB2 net012 VSS NMOS W=360n L=250n
M4 IB2 net16 VSS VSS NMOS W=720n L=360n
M2 net18 net18 VSS VSS NMOS W=960n L=360n
M3 net16 net18 VSS VSS NMOS W=480n L=250n
M1 net18 VOUT1 IB1 VDD PMOS W=480n L=130n
M100 net16 VIN1 IB1 VDD PMOS w=8u l=0.5u
R1 net012 VOUT1 1.5k
C0 VOUT1 VSS 5p
.end
