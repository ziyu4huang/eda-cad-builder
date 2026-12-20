* simple_rename_propagation_007
* source_path=corpus/db/simple/575.sp
C1 VOUT2 VSS 2p
C0 VSS VOUT1 2p
L1 VDD VOUT2 6.8n
L0 VDD VOUT1 10n
M2 net8 VIN1 VSS VSS NMOS W=480n L=720n
M1 VOUT2 VOUT1 net8 VSS NMOS W=1.92u L=130n
M0 VOUT1 VOUT2 net8 VSS NMOS W=2.88u L=360n
.end
