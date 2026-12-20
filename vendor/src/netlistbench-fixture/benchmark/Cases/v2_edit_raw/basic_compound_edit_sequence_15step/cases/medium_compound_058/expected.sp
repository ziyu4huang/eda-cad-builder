* medium_compound_058
* source_path=corpus/db/medium/align_fully_differential_LG_nmos_l1_cr1_1_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=720n l=0.5u
M101 net2 net1 vdd! vdd! PMOS w=2e-6 l=0.24u
M3 net0 net5 net3 gnd! NMOS w=0.000001 L=1u
M100 net2 net6 net3 gnd! NMOS w=1u l=0.24u
M6 net1 net7 gnd! gnd! NMOS w=0.000004 L=1u
M7 net7 net1 vdd! vdd! PMOS W=5.76u L=180n
M8 net1 net1 net0 vdd! PMOS W=7.68u L=500n
M9 net7 ctrl_6c5a29 gnd! gnd! NMOS W=5.76u L=250n
L100 vdd! net1 100n
I100 net7 net4 DC 20u
M102 net4 net6 net6 vdd! PMOS w=0.5u l=0.18u
L101 vdd! net4 10n
L102 net4 net3 1n
.end
