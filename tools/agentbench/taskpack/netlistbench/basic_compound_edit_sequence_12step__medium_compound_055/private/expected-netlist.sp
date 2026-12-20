* medium_compound_055
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS w=1u L=1u
M2 net0 net2 net3 net4 PMOS W=3.84u l=2.4e-7
M102 net3 net6 vdd! vdd! NMOS w=0.8u l=0.24u
M101 net6 net7 gnd! gnd! PMOS w=0.8u l=0.24u
M6 net7 net7 net8 gnd! NMOS W=5.76u L=180n
M100 net8 net9 gnd! gnd! NMOS w=0.5u l=0.35u
M9 net7 net8 net4 vdd! PMOS W=7.68u L=250n
M10 net8 net8 vdd! vdd! PMOS W=480n L=250n
M11 neth net11 net9 gnd! NMOS W=720n L=130n
M12 net11 net9 gnd! gnd! NMOS W=1.92u L=1u
M13 neth neth vdd! vdd! PMOS W=960n L=720n
M14 net11 neth vdd! vdd! PMOS W=960n L=720n
R100 net0 net9 17
.end
