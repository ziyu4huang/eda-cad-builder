* simple_device_remove_005
* source_path=corpus/db/simple/508.sp
M2 VIF2 VLO2 net8 VSS NMOS W=3.84u L=360n
M3 VIF1 VLO1 net8 VSS NMOS W=960n L=720n
M0 net8 VRF1 VSS VSS NMOS W=1.92u L=130n
R0 VDD VIF1 1.8k
R1 VDD VIF2 330
M1 net06 VB1 VDD VDD PMOS W=2.88u L=500n
C0 net06 VSS 10p
L0 net06 net8 2n
.end
