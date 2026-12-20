* medium_compound_040
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr14_2_flat.sp
M1 net3 net4 net2 gnd! NMOS W=3.84u L=720n
M100 net2 net5 gnd! gnd! PMOS w=4u l=0.5u
M101 net0 net3 vdd! vdd! NMOS w=2e-6 l=0.5u
M4 net3 net3 vdd! vdd! PMOS W=360n L=130n
M5 net5 net5 gnd! gnd! NMOS W=2.88u L=250n
M6 net6 net7 gnd! net1 NMOS W=360n L=1u
M102 net5 net6 vdd! vdd! PMOS w=0.35u l=0.5u
M8 net6 net6 vdd! vdd! PMOS W=5.76u L=360n
M103 net8 net7 gnd! gnd! PMOS w=1u l=2.4e-7
M10 net9 net7 gnd! gnd! NMOS W=1.44u L=360n
M11 net8 net8 vdd! vdd! PMOS w=0.000004 L=500n
M12 net7 net8 net0 vdd! PMOS W=2.88u L=500n
C100 net1 net0 100p
.end
