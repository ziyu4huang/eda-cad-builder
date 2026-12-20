* medium_device_remove_031
* source_path=corpus/db/medium/1100.sp
M1 net16 net12 VSS VSS NMOS W=480n L=180n
M0 net12 VIN1 VSS VSS NMOS W=1.44u L=250n
R1 VOUT1 VSS 15k
R0 VB1 VIN1 1.2k
L7 VSS VOUT1 68n
L6 net19 net20 33n
L5 net18 net19 68n
L4 net16 net18 4.7n
L3 net16 VDD 33n
L2 net12 VB2 47n
L1 VB2 net10 4.7n
L0 net10 net12 1n
C6 VOUT1 VSS 20f
C5 VOUT1 net20 10p
C4 net20 VSS 1p
C3 net19 VSS 200f
C2 net18 VSS 200f
C1 VB2 net10 10p
C0 net10 net12 1p
M2 net16 VCONT1 VDD VDD PMOS W=5.76u L=1u
.end
