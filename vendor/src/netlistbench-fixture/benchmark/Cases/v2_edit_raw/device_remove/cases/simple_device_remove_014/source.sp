* simple_device_remove_014
* source_path=corpus/db/simple/854.sp
M5 net02 net07 VSS VSS NMOS W=960n L=500n
M4 IB1 net07 VSS VSS NMOS W=480n L=180n
M3 net05 net02 net07 VSS NMOS W=1.92u L=1u
R0 net07 VSS 27k
M2 IB2 net05 VDD VDD PMOS W=480n L=1u
M1 net02 net05 VDD VDD PMOS W=1.44u L=250n
M0 net05 net05 VDD VDD PMOS W=480n L=1u
.end
