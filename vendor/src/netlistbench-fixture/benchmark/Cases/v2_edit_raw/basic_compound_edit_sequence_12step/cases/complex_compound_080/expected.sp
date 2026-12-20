* complex_compound_080
* source_path=corpus/db/complex/align_single_ended_current_mirror_LG_pnmos_cr4_2_flat.sp
M0 net0 net0 gnd! gnd! NMOS W=480n L=360n
M2 net2 net3 net4 gnd! NMOS W=5.76u L=130n
M3 net5 net6 net4 gnd! NMOS W=720n L=720n
M4 net4 net7 gnd! gnd! NMOS W=3.84u L=250n
M5 net0 net5 vdd! vdd! PMOS W=2.88u L=1u
M6 net1 net2 vdd! vdd! PMOS W=480n L=250n
M103 net2 net2 vdd! vdd! PMOS w=0.5u l=0.5u
M9 net7 net7 gnd! gnd! NMOS W=2.88u L=180n
M10 net8 net9 gnd! gnd! NMOS w=0.000004 L=180n
M11 net9 net9 gnd! gnd! NMOS W=960n L=1u
M12 net7 net8 vdd! vdd! PMOS W=960n L=130n
M14 net9 net10 vdd! vdd! PMOS W=1.44u L=130n
M16 net14 net15 net11 net7 NMOS W=2.88u L=1u
M17 net12 net12 net11 gnd! NMOS W=5.76u L=250n
M18 net15 net15 net14 gnd! NMOS W=1.92u L=130n
M19 net13 net13 gnd! gnd! NMOS W=360n L=180n
M20 net10 net14 gnd! gnd! NMOS W=480n L=360n
M21 net12 net10 vdd! vdd! PMOS W=7.68u L=1u
M100 net13 net10 vdd! vdd! NMOS w=4u l=0.5u
M24 net10 net10 vdd! vdd! PMOS W=3.84u L=1u
M101 net7 net7 net8 vdd! PMOS w=2e-6 l=2.4e-7
M102 net11 net0 net1 vdd! PMOS w=0.5u l=0.35u
I100 net9 net13 DC 20u
.end
