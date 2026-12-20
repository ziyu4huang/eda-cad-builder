* medium_compound_030
* source_path=corpus/db/medium/align_single_ended_current_mirror_pmos_LG_pnmos_cr16_1_flat.sp
M0 netv net1 vdd! vdd! PMOS W=1.44u L=180n
M1 net1 net1 vdd! vdd! PMOS W=1.92u l=0.35u
M2 net2 net3 net4 net5 PMOS W=7.68u L=250n
M3 vdd! net7 net4 net5 PMOS W=7.68u L=360n
M4 net4 net8 vdd! vdd! PMOS W=3.84u L=1u
M5 netv net2 gnd! gnd! NMOS W=1.92u L=500n
M6 net1 netv gnd! gnd! NMOS W=2.88u L=360n
M7 net2 net2 gnd! gnd! NMOS w=2u L=360n
M8 net6 net6 gnd! gnd! NMOS W=5.76u l=0.00000035
M9 net9 net9 gnd! gnd! NMOS w=2u L=250n
M10 net8 net10 gnd! gnd! NMOS w=1u L=720n
M12 net12 net8 vdd! vdd! PMOS W=5.76u L=250n
M13 net8 net8 vdd! vdd! PMOS W=360n L=720n
M100 net10 net11 vdd! vdd! PMOS w=0.8u l=0.5u
M101 net11 net11 net12 vdd! NMOS w=0.35u l=2.4e-7
V100 net8 net6 DC 0.6
C100 net8 net1 3p
C101 vdd! net5 2e-12
.end
