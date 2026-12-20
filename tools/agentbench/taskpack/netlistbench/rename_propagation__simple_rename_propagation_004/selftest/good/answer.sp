* simple_rename_propagation_004
* source_path=corpus/db/simple/352.sp
M4 net012 VIN2 nety VSS NMOS W=960n L=180n
M1 VDD VIN1 nety VSS NMOS W=1.92u L=720n
M3 VDD net012 VOUT1 VSS NMOS W=960n L=360n
R2 VOUT1 VSS 220
C1 net012 VSS 500f
C2 VOUT1 VSS 500f
M9 net012 VB1 VDD VDD PMOS W=960n L=180n
.end
