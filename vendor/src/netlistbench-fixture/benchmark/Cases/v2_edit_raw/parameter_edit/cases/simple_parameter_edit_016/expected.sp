* simple_parameter_edit_016
* source_path=corpus/db/simple/179.sp
M2 VOUT1 net6 VDD VDD PMOS W=960n L=360n
R0 VB1 net7 270
R1 net6 VOUT1 39k
M0 net11 VIN1 VSS VSS NMOS W=1.44u L=500n
M1 VOUT1 net7 net11 VSS NMOS W=960n L=1u
C1 VSS net6 1.5p
C0 net7 VOUT1 5p
.end
