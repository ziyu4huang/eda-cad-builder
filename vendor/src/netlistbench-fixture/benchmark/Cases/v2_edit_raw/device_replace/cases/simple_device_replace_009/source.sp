* simple_device_replace_009
* source_path=corpus/db/simple/221.sp
M10 VOUT2 VIN2 net05 VSS NMOS W=2.88u L=250n
M9 VOUT1 VIN1 net04 VSS NMOS W=7.68u L=1u
M8 net05 VB1 VSS VSS NMOS W=2.88u L=720n
M7 net04 VB1 VSS VSS NMOS W=1.44u L=180n
R3 net04 net05 27k
R2 VOUT2 VDD 22k
R1 VOUT1 VDD 100
.end
