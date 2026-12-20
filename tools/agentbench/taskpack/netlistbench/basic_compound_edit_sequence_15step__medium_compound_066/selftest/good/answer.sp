* medium_compound_066
* source_path=corpus/db/medium/align_single_ended_LG_nmos_l1_cr4_2_flat.sp
M0 net0 net1 netr gnd! NMOS W=2.88u L=500n
M1 net3 net4 netr gnd! NMOS W=720n L=250n
M2 netr net5 gnd! gnd! NMOS W=360n L=1u
M3 net0 net3 net5 vdd! PMOS W=480n L=360n
M4 net3 net3 vdd! vdd! PMOS w=0.000004 L=360n
M5 net9 net5 gnd! gnd! NMOS W=480n L=720n
M102 net6 net7 gnd! gnd! NMOS w=8u l=0.18u
M7 net5 net6 vdd! vdd! PMOS W=360n L=250n
M8 net6 net6 vdd! vdd! PMOS W=1.44u L=1u
M9 net8 net9 net7 gnd! NMOS w=4e-6 L=720n
M10 net10 net11 net8 gnd! NMOS W=7.68u L=720n
M100 net9 net9 net8 gnd! NMOS w=0.35u l=0.5u
M12 net11 net11 net10 gnd! NMOS W=3.84u L=180n
M13 net7 net7 gnd! gnd! NMOS w=1u L=250n
M14 net12 net7 gnd! gnd! NMOS W=720n L=1u
M15 net9 net12 vdd! vdd! PMOS w=1e-6 L=360n
M16 net11 net12 vdd! vdd! PMOS W=480n L=130n
L100 net3 net1 1n
M101 net11 net3 net10 vdd! PMOS w=1u l=2.4e-7
L101 net11 net1 1n
.end
