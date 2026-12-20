* complex_compound_069
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS w=0.000004 L=500n
M1 net2 net1 vdd! vdd! PMOS W=3.84u L=360n
M2 net3 net4 net0 vdd! PMOS W=360n L=1u
M101 net1 net4 net2 vdd! PMOS w=8u l=2.4e-7
M4 net5 net6 net7 net8 PMOS W=1.92u L=180n
M5 net9 net10 net7 net8 PMOS W=960n l=0.00000018
M100 net12 net5 gnd! gnd! PMOS w=8u l=0.5u
M8 net13 net9 gnd! gnd! NMOS W=360n L=360n
M9 netn net5 gnd! gnd! NMOS W=360n L=180n
M10 net15 net9 gnd! net9 NMOS W=1.92u L=180n
M104 net3 net16 net12 gnd! PMOS w=8u l=0.18u
M102 net1 net16 net13 gnd! PMOS w=2e-6 l=2.4e-7
M13 net5 net16 netn gnd! NMOS W=3.84u L=720n
M103 net9 net16 net15 gnd! PMOS w=2e-6 l=0.18u
M15 net17 net18 gnd! gnd! NMOS W=7.68u L=180n
M16 net18 net18 net17 gnd! NMOS w=0.000001 L=720n
M17 net18 net16 vdd! vdd! PMOS w=0.000001 L=250n
M18 net18 net19 net20 gnd! NMOS w=2e-6 L=500n
M19 net19 net20 gnd! gnd! NMOS W=480n L=360n
M21 net19 net18 vdd! vdd! PMOS w=0.000002 L=130n
.end
