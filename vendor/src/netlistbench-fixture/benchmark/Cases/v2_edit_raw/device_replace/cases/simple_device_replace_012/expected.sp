* simple_device_replace_012
* source_path=corpus/db/simple/466.sp
L100 net07 VOUT1 22n
R0 VIN1 net09 15k
C1 VSS IB1 2p
C0 net09 net07 20f
M0 VOUT1 net07 VSS VSS NMOS W=480n L=250n
M2 VOUT1 net07 IB1 VDD PMOS W=1.92u L=720n
.end
