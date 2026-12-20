* medium_compound_057
* source_path=corpus/db/medium/align_single_ended_two_stage_LG_pnmos_4_cr15_1_flat.sp
M102 net0 net1 vdd! vdd! NMOS w=1u l=0.18u
M1 net2 net1 vdd! ctrl_7f8a35 PMOS W=480n L=1u
M2 ctrl_5441c2 net2 vdd! vdd! PMOS W=2.88u L=1u
M101 net3 net3 gnd! gnd! NMOS w=4u l=0.5u
M5 net0 net5 net6 gnd! NMOS W=3.84u L=500n
M7 net6 net8 gnd! gnd! NMOS W=720n L=1u
M8 net4 net3 gnd! ctrl_a1933d NMOS W=480n L=720n
M103 net8 net8 gnd! gnd! PMOS w=2e-6 l=0.35u
M105 net9 net10 gnd! gnd! NMOS w=0.8u l=0.24u
M11 net10 net10 gnd! gnd! NMOS w=0.000004 L=130n
M100 net8 net9 vdd! vdd! NMOS w=1u l=0.24u
M13 net9 net6 vdd! vdd! PMOS W=3.84u L=180n
M14 net10 net11 vdd! ctrl_528a9b PMOS W=360n L=360n
M15 net11 net11 vdd! vdd! PMOS W=480n L=720n
R100 net0 net8 1k
M104 net0 net0 net6 vdd! PMOS w=0.5u l=2.4e-7
.end
