* simple_device_replace_018
* source_path=corpus/db/simple/114.sp
M2 IOUT1 net07 net016 VSS NMOS W=3.84u L=360n
M1 net016 IOUT1 VSS VSS NMOS W=960n L=1u
M4 net07 net09 net010 VSS NMOS W=1.92u L=180n
M0 net010 net010 VSS VSS NMOS W=960n L=180n
R1 VDD net09 470
R100 net09 net07 2.2k
.end
