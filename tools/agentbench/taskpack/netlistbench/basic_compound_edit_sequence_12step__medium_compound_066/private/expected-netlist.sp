* medium_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr4_2_flat.sp
M102 net0 net1 net2 gnd! NMOS w=2e-6 l=0.5u
M1 net3 net4 net2 gnd! NMOS W=720n L=250n
M2 net2 net5 gnd! gnd! NMOS W=360n L=1u
M5 net5 net5 gnd! gnd! NMOS W=480n L=720n
M100 net6 net7 gnd! gnd! PMOS w=2e-6 l=0.35u
M7 net5 net6 vdd! vdd! PMOS W=360n L=250n
M8 net6 net6 vdd! vdd! PMOS w=2u L=1u
M9 net8 net9 net7 gnd! NMOS W=960n l=0.18u
M10 nett net11 net8 gnd! NMOS W=7.68u L=720n
M12 net11 net11 nett gnd! NMOS W=3.84u L=180n
M13 net7 net7 gnd! gnd! NMOS W=2.88u L=250n
M14 net12 nett gnd! gnd! NMOS W=720n L=1u
M15 net9 net12 vdd! vdd! PMOS W=960n L=360n
M101 net11 net12 vdd! vdd! NMOS w=0.35u l=0.24u
M17 net7 net12 vdd! vdd! PMOS W=1.44u l=0.00000018
V100 net0 vdd! DC 1.8
.end
