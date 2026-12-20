* simple_device_replace_017
* source_path=corpus/db/simple/413.sp
M1 VOUT1 net32 VSS VSS NMOS W=360n L=360n
M0 net32 VOUT1 VSS VSS NMOS W=7.68u L=1u
R1 VDD VOUT1 1.5k
R0 VDD net32 820
C1 VDD VOUT1 100f
C0 VDD net32 50f
L1 VDD VOUT1 22n
R100 VDD net32 4.7k
.end
