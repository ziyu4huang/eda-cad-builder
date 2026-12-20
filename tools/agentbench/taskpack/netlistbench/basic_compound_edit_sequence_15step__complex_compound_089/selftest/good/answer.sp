* complex_compound_089
* source_path=corpus/db/complex/align_single_ended_miller_compensated_pmos_LG_pmos_l1_cr4_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=480n L=500n
M1 net1 net2 ctrl_dda14d gnd! NMOS W=720n L=720n
M100 net2 net2 gnd! gnd! NMOS w=8u l=0.18u
M3 net0 net3 vdd! vdd! PMOS W=720n L=360n
M103 net4 net3 vdd! vdd! PMOS w=2e-6 l=0.18u
M5 net1 net5 net4 net6 PMOS W=7.68u l=0.00000035
M6 net2 net7 net4 net6 PMOS W=360n L=130n
M7 net3 net8 gnd! gnd! NMOS W=5.76u L=130n
M8 net8 net8 gnd! gnd! NMOS W=5.76u l=0.35u
M10 net8 net9 vdd! vdd! PMOS W=1.92u l=0.35u
M101 net10 net11 net12 gnd! NMOS w=1u l=0.24u
M12 net13 net14 net10 gnd! NMOS W=480n l=0.0000005
M13 net11 net11 net10 gnd! NMOS W=360n L=360n
M14 net14 net14 net13 net13 NMOS W=480n L=360n
M102 net12 net12 gnd! gnd! NMOS w=0.35u l=0.35u
M16 net9 net13 gnd! gnd! NMOS W=7.68u L=1u
M17 net11 net9 vdd! vdd! PMOS W=480n L=500n
M18 net14 net9 vdd! vdd! PMOS W=7.68u L=180n
M19 net12 net10 vdd! vdd! PMOS W=7.68u L=130n
M20 net9 net9 vdd! vdd! PMOS w=4u L=360n
L100 net13 net10 1n
I100 net14 net0 DC 5e-5
.end
