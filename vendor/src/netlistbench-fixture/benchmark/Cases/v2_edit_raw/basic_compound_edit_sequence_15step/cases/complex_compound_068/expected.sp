* complex_compound_068
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 net2 vdd! PMOS W=1.44u l=0.35u
M103 net7 net1 net8 vdd! NMOS w=0.35u l=0.24u
M4 net2 net0 vdd! vdd! PMOS W=2.88u L=360n
M5 net4 net3 vdd! net1 PMOS W=3.84u L=500n
M6 net6 net0 vdd! vdd! PMOS W=3.84u L=500n
M7 net8 net3 vdd! vdd! PMOS W=720n l=0.00000024
M8 net5 netq net10 gnd! NMOS W=480n L=1u
M9 net7 netq net11 gnd! NMOS W=960n L=180n
M10 net3 net12 net13 gnd! NMOS W=1.92u L=250n
M11 net0 net14 net13 gnd! NMOS W=1.44u L=720n
M101 net13 net15 gnd! gnd! NMOS w=8u l=2.4e-7
M14 net11 net5 gnd! gnd! NMOS W=5.76u L=720n
M100 net16 net17 gnd! gnd! PMOS w=0.8u l=0.5u
M16 net17 net17 net16 gnd! NMOS w=2e-6 L=500n
M17 net17 netq vdd! vdd! PMOS W=960n L=500n
M18 net17 net18 net19 gnd! NMOS W=7.68u L=720n
M102 net18 net19 gnd! gnd! PMOS w=0.35u l=0.5u
M20 net17 net17 net2 vdd! PMOS W=5.76u L=130n
M21 net18 net17 vdd! vdd! PMOS W=960n L=180n
I100 net2 net6 DC 20u
R100 net11 net18 10k
.end
