* simple_device_add_018
* source_path=corpus/db/simple/519.sp
M4 VIF2 VLO2 net01 VSS NMOS W=7.68u L=500n
M5 VIF1 VLO1 net01 VSS NMOS W=960n L=180n
M0 net01 VRF1 VSS VSS NMOS W=5.76u L=250n
L0 VIF1 VDD 4.7n
L2 VIF2 VDD 4.7n
M100 VSS VIF1 VRF1 VSS NMOS w=2e-6 l=2.4e-7
.end
