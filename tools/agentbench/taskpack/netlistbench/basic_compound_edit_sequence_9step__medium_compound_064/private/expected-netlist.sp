* medium_compound_064
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pmos_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M1 net1 net1 vdd! vdd! PMOS W=360n L=720n
M2 net2 net3 net4 net5 PMOS w=4u L=130n
M3 net6 net7 gnd! net5 PMOS W=3.84u L=250n
M5 net0 net2 gnd! gnd! NMOS W=720n l=1.8e-7
M6 net1 net6 gnd! gnd! NMOS W=5.76u l=0.5u
M7 net2 net2 gnd! gnd! NMOS W=5.76u l=0.00000035
M8 net6 net6 gnd! gnd! NMOS W=7.68u L=1u
M9 net8 netf gnd! gnd! NMOS W=720n L=500n
M10 net8 net8 vdd! vdd! PMOS W=960n L=180n
M11 net10 net11 netf gnd! NMOS W=960n L=360n
M12 net11 netf gnd! gnd! NMOS W=1.92u L=360n
M13 net10 net10 vdd! vdd! PMOS W=2.88u L=720n
M14 net11 net10 vdd! vdd! PMOS W=2.88u L=500n
V100 net10 net0 DC 1.2
I100 gnd! net11 DC 75u
.end
