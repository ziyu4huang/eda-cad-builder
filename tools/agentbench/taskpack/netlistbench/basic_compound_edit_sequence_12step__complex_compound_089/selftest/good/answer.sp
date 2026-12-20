* complex_compound_089
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 netl gnd! gnd! NMOS W=480n L=500n
M1 netl net2 gnd! gnd! NMOS W=720n L=720n
M2 net2 net2 gnd! gnd! NMOS w=0.0000005 L=1u
M3 net0 net3 vdd! vdd! PMOS w=4u L=360n
M101 net4 net3 vdd! vdd! NMOS w=1u l=2.4e-7
M5 netl net5 net4 net6 PMOS W=7.68u L=720n
M6 net2 net7 net4 net6 PMOS W=360n L=130n
M7 net3 net8 net7 gnd! NMOS W=5.76u L=130n
M8 net8 net8 gnd! gnd! NMOS W=5.76u L=360n
M9 net3 net3 vdd! vdd! PMOS w=2e-6 L=1u
M10 net8 net9 vdd! vdd! PMOS W=1.92u L=250n
M11 net10 net11 net12 gnd! NMOS W=3.84u L=360n
M12 net13 net11 net10 gnd! NMOS W=480n L=500n
M100 net11 net11 net10 gnd! NMOS w=0.8u l=0.35u
M14 net14 net14 net13 gnd! NMOS W=480n L=360n
M15 net12 ctrl_00d00d gnd! gnd! NMOS W=480n L=180n
M17 net11 net9 vdd! vdd! PMOS W=480n L=500n
M18 net14 net9 vdd! vdd! PMOS W=7.68u L=180n
M19 net12 net9 vdd! vdd! PMOS W=7.68u l=0.00000035
M102 net9 net9 vdd! vdd! NMOS w=4u l=0.5u
.end
