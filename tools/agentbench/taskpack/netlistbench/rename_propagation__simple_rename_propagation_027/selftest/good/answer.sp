* simple_rename_propagation_027
* source_path=corpus/db/simple/303.sp
M0 netd VB1 IB1 VSS NMOS W=1.44u L=130n
M1 net012 VIN1 VSS VSS NMOS W=720n L=360n
M4 VOUT1 netd net012 VSS NMOS W=480n L=180n
R0 VDD VOUT1 8.2k
M3 IB1 net012 VDD VDD PMOS W=720n L=250n
.end
