* complex_compound_069
* source_path=corpus/db/complex/align_single_ended_cascode_current_mirror_pmos_LG_load_biasn_LV_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=480n L=500n
M1 net2 net1 vdd! vdd! PMOS W=3.84u L=360n
M2 net3 net4 net0 vdd! PMOS W=360n L=1u
M3 ctrl_699feb net4 net2 vdd! PMOS W=5.76u L=360n
M4 net5 net6 net7 net8 PMOS W=1.92u L=180n
M5 net9 net10 net7 net8 PMOS W=960n L=180n
M6 net7 net11 vdd! vdd! PMOS W=1.44u L=360n
M7 net12 net5 gnd! gnd! NMOS W=1.92u L=500n
M8 net13 net9 gnd! gnd! NMOS W=360n L=360n
M9 net14 net5 gnd! gnd! NMOS W=360n L=180n
M10 net15 net9 gnd! gnd! NMOS W=1.92u L=180n
M11 net3 net16 net12 gnd! NMOS W=3.84u L=1u
M12 net1 net16 net13 gnd! NMOS w=5e-7 L=130n
M13 net5 net16 net14 gnd! NMOS W=3.84u L=720n
M14 net9 net16 net15 gnd! NMOS W=360n L=180n
M15 net17 net18 gnd! gnd! NMOS W=7.68u L=180n
M16 net18 net18 net17 gnd! NMOS W=360n L=720n
M17 net18 net16 vdd! vdd! PMOS W=960n L=250n
M18 net18 net19 net20 gnd! NMOS W=7.68u L=500n
M19 net19 net20 gnd! gnd! NMOS W=480n L=360n
M20 net18 net18 vdd! vdd! PMOS W=3.84u L=180n
M21 net19 net18 vdd! vdd! PMOS W=5.76u L=130n
M100 gnd! net7 gnd! vdd! PMOS w=1u l=2.4e-7
.end
