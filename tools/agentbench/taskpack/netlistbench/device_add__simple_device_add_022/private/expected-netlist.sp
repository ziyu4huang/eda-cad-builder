* simple_device_add_022
* source_path=corpus/db/simple/262.sp
R0 VDD net23 470
R1 IIN1 VOUT1 1.2k
R2 VSS VOUT1 18k
M1 VDD net23 VOUT1 VSS NMOS W=5.76u L=1u
M0 net23 IIN1 VSS VSS NMOS W=3.84u L=130n
I100 VDD VSS DC 35u
.end
