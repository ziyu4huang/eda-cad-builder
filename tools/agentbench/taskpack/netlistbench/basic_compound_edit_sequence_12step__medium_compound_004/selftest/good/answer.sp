* medium_compound_004
* source_path=corpus/db/medium/align_fully_differential_LG_pnmos_4_cr14_2_flat.sp
M0 netw net1 vdd! vdd! PMOS W=720n L=500n
M1 net2 net1 vdd! vdd! PMOS W=360n l=0.00000035
M2 net3 netv gnd! gnd! NMOS W=2.88u L=500n
M3 netw net5 net3 gnd! NMOS W=480n L=180n
M101 net2 net6 net3 gnd! PMOS w=2e-6 l=0.35u
M5 netv netv gnd! gnd! NMOS W=5.76u L=130n
M100 net1 net7 gnd! gnd! NMOS w=2e-6 l=0.24u
M7 net7 net7 gnd! gnd! NMOS W=1.92u l=0.00000035
M8 netv net1 vdd! vdd! PMOS W=360n L=130n
M9 net1 net1 vdd! vdd! PMOS w=0.5u L=360n
M102 net9 net8 vdd! vdd! PMOS w=0.8u l=2.4e-7
.end
