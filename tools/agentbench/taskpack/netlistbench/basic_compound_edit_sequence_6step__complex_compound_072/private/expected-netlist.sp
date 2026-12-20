* complex_compound_072
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_4_cr5_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=3.84u L=130n
M1 net1 net0 gnd! ctrl_f73d11 NMOS W=3.84u L=180n
M2 net2 net3 net4 gnd! NMOS W=1.92u L=360n
M3 net5 net6 net4 gnd! NMOS W=1.44u L=250n
M4 net4 net7 gnd! gnd! NMOS W=2.88u L=500n
M5 net0 net5 vdd! vdd! PMOS W=5.76u L=1u
M7 net2 net2 vdd! vdd! PMOS W=960n L=250n
M100 net5 net5 vdd! vdd! NMOS w=4u l=0.18u
M9 net7 net7 gnd! gnd! NMOS W=360n L=360n
M10 net8 net9 gnd! gnd! NMOS W=720n L=360n
M11 net9 net9 gnd! gnd! NMOS W=960n L=720n
M12 net7 net8 vdd! vdd! PMOS W=720n L=250n
M13 net8 net8 vdd! vdd! PMOS W=5.76u L=250n
M14 net9 netk vdd! vdd! PMOS W=480n L=250n
M15 net11 net11 gnd! gnd! NMOS W=3.84u l=3.5e-7
M16 net12 net11 gnd! gnd! NMOS W=5.76u L=360n
M17 netk net13 net12 gnd! NMOS W=480n L=720n
M18 net13 net13 gnd! gnd! NMOS W=7.68u L=500n
M19 net11 netk vdd! vdd! PMOS W=480n L=720n
M20 netk netk vdd! vdd! PMOS W=7.68u L=720n
M21 net13 netk vdd! vdd! PMOS W=7.68u L=180n
M101 net5 ctrl_f73d11 net2 0 NMOS w=2e-6 l=0.18u
.end
