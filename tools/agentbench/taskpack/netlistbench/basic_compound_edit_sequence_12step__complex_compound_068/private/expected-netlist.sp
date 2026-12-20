* complex_compound_068
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 netw vdd! PMOS W=1.44u L=720n
M1 net3 net1 net4 vdd! PMOS W=720n L=360n
M2 net5 net1 net6 vdd! PMOS W=720n l=0.00000024
M3 net7 net1 net8 vdd! PMOS W=360n L=500n
M4 netw net0 vdd! vdd! PMOS W=2.88u L=360n
M5 net4 net3 vdd! vdd! PMOS W=3.84u L=500n
M6 net6 net0 vdd! vdd! PMOS W=3.84u L=500n
M7 net8 net3 vdd! vdd! PMOS w=0.5u L=180n
M8 net5 net12 net10 gnd! NMOS W=480n L=1u
M9 net7 net9 netm gnd! NMOS W=960n L=180n
M102 net3 net12 net13 gnd! PMOS w=8u l=0.18u
M11 net0 net14 net13 gnd! NMOS W=1.44u L=720n
M12 net13 net6 gnd! gnd! NMOS W=480n L=720n
M14 netm net5 gnd! gnd! NMOS W=5.76u L=720n
M15 net16 net17 gnd! gnd! NMOS W=960n L=250n
M101 net17 net9 vdd! vdd! NMOS w=8u l=0.5u
M18 net17 net18 net19 gnd! NMOS W=7.68u L=720n
M19 net18 net19 gnd! gnd! NMOS W=960n L=250n
M20 net17 net17 vdd! vdd! PMOS W=5.76u L=130n
M100 net18 net17 vdd! vdd! PMOS w=0.35u l=2.4e-7
V100 gnd! net4 DC 0.9
.end
