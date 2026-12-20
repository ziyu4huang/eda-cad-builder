* medium_device_replace_045
* source_path=corpus/db/medium/1139.sp
L0 VDD net42 10n
I100 net44 net45 20u
L1 VDD net47 10n
C3 VDD net45 100f
C2 net45 VSS 500f
C0 net47 net42 10p
M3 IB1 IB1 VSS VSS NMOS W=360n L=500n
M2 net45 IB1 VSS VSS NMOS W=360n L=720n
M1 net47 net42 net44 VSS NMOS W=360n L=250n
M0 net42 net47 net44 VSS NMOS W=5.76u L=250n
.end
