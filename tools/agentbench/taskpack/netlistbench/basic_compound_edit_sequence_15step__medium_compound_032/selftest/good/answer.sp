* medium_compound_032
* source_path=corpus/db/medium/align_single_ended_miller_compensated_pmos_LG_pnmos_4_cr13_1_flat.sp
M0 net0 net1 gnd! gnd! NMOS W=7.68u L=720n
M1 net1 net2 gnd! gnd! NMOS W=480n L=720n
M2 net2 net2 gnd! gnd! NMOS W=5.76u l=0.00000035
M3 net0 net3 vdd! net10 PMOS W=7.68u L=500n
M4 net4 net3 vdd! vdd! PMOS W=5.76u L=180n
M102 net2 net7 net4 net6 NMOS w=0.35u l=0.35u
M101 net8 net8 gnd! gnd! NMOS w=2e-6 l=0.18u
M9 net9 ctrl_46e5c8 gnd! gnd! NMOS W=3.84u L=500n
M103 net8 net3 vdd! vdd! NMOS w=0.8u l=2.4e-7
M11 net3 net3 vdd! vdd! PMOS W=5.76u L=500n
M12 net9 net10 vdd! vdd! PMOS W=3.84u L=360n
M13 net10 nett gnd! gnd! NMOS W=2.88u L=250n
M14 nett nett gnd! gnd! NMOS W=3.84u L=720n
M15 net10 net10 vdd! vdd! PMOS W=7.68u L=250n
M16 nett net10 vdd! vdd! PMOS W=2.88u L=250n
M100 net0 net6 net0 0 NMOS w=2e-6 l=0.35u
L100 net10 net1 100n
C100 vdd! net2 2e-12
R100 gnd! nett 17
R101 nett net3 2e4
V100 net2 net3 DC 0.6
.end
