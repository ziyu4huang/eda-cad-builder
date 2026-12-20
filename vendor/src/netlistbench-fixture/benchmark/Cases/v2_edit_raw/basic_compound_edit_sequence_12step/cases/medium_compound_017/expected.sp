* medium_compound_017
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr1_1_flat.sp
M100 net0 net1 vdd! vdd! NMOS w=0.35u l=0.18u
M102 net1 net1 vdd! vdd! PMOS w=0.8u l=0.35u
M3 netb net7 net4 net5 PMOS W=480n L=720n
M101 net4 net8 vdd! vdd! NMOS w=4u l=0.18u
M5 net0 gnd! gnd! gnd! NMOS W=1.44u L=180n
M6 net1 netb gnd! gnd! NMOS W=1.44u L=130n
M7 net2 net2 gnd! gnd! NMOS W=3.84u l=5e-7
M8 netb netb gnd! gnd! NMOS W=360n L=720n
M9 net8 ctrl_b29f2c gnd! gnd! NMOS W=960n L=500n
M11 net9 net9 net9 gnd! NMOS W=1.44u L=360n
C100 net3 vdd! 3p
I100 net7 net8 DC 75u
.end
