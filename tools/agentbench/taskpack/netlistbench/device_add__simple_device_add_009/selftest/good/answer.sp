* simple_device_add_009
* source_path=corpus/db/simple/507.sp
M0 net5 VRF1 VSS VSS NMOS W=960n L=360n
M3 VIF1 VLO1 net5 VSS NMOS W=720n L=720n
M2 VIF2 VLO2 net5 VSS NMOS W=5.76u L=360n
R0 VDD VIF1 820
R1 VDD VIF2 3.3k
M1 net5 VB1 VDD VDD PMOS W=2.88u L=130n
L100 net5 VB1 10n
.end
