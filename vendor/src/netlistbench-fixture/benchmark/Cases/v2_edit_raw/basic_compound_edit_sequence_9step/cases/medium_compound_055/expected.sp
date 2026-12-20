* medium_compound_055
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=1u
M1 net1 net1 gnd! gnd! NMOS W=3.84u l=2.4e-7
M2 net0 net2 net3 net4 PMOS W=3.84u L=180n
M3 net1 net5 net3 net4 PMOS W=480n l=0.35u
M102 net6 net7 gnd! gnd! NMOS w=8u l=0.18u
M6 net7 net7 gnd! gnd! NMOS W=5.76u L=180n
M7 net8 net9 gnd! gnd! NMOS W=7.68u L=180n
M8 net6 net6 net4 vdd! PMOS W=360n L=130n
M9 net7 net8 vdd! vdd! PMOS w=4e-6 L=250n
M100 net8 net8 vdd! vdd! NMOS w=4u l=0.24u
M101 net10 net11 net9 gnd! NMOS w=2e-6 l=0.24u
M12 net11 net9 gnd! gnd! NMOS W=1.92u L=1u
M13 net10 net10 vdd! vdd! PMOS W=960n L=720n
M14 net11 net10 vdd! vdd! PMOS W=960n L=720n
R100 net3 net6 4.7k
.end
