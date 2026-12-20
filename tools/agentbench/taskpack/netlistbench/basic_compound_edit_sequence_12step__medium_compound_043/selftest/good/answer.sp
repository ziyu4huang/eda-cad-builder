* medium_compound_043
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=1.44u L=180n
M1 net2 net1 vdd! vdd! PMOS w=0.000004 L=360n
M2 net3 net4 gnd! gnd! NMOS w=4e-6 L=720n
M3 net0 net5 net3 ctrl_68f668 NMOS W=7.68u L=1u
M5 net4 net4 gnd! ctrl_6af598 NMOS W=360n L=180n
M6 net4 net7 vdd! vdd! PMOS w=1u L=500n
M101 net7 net8 net9 gnd! NMOS w=0.5u l=0.18u
M8 net8 ctrl_6af598 gnd! gnd! NMOS W=7.68u L=180n
M100 net8 net7 vdd! vdd! NMOS w=4u l=0.18u
C100 net8 0 0.4p
R100 gnd! net7 1k
.end
