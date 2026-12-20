* medium_device_replace_032
* source_path=corpus/db/medium/1179.sp
M6 net28 net23 VDD VDD PMOS W=360n L=360n
M5 net29 net9 VDD VDD PMOS W=1.44u L=500n
M4 VSS VB1 net26 VDD PMOS W=7.68u L=130n
M1 net23 net9 VDD VDD PMOS W=7.68u L=250n
M0 net9 net23 VDD VDD PMOS W=7.68u L=1u
C2 VCONT1 VSS 5p
C1 VCONT1 net23 2p
C0 VCONT1 net9 5p
L5 net28 VSS 6.8n
L4 net29 VSS 10n
L3 net27 net26 33n
L2 net23 net27 4.7n
L1 net8 net26 47n
L0 net9 net8 68n
M100 net27 VCONT2 net26 VSS PMOS w=1u l=2.4e-7
M2 net8 VCONT2 net26 VSS NMOS W=7.68u L=360n
.end
