* simple_device_replace_015
* source_path=corpus/db/simple/342.sp
R3 net08 net010 10k
R2 VOUT1 VSS 180
I100 net010 VIN1 75u
C3 VOUT1 net08 10f
C0 VDD net010 500f
C2 VOUT1 VSS 100f
M1 VOUT1 net010 VDD VDD PMOS W=3.84u L=180n
.end
