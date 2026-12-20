* medium_compound_050
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_l1_cr3_2_flat.sp
M0 net0 net1 net2 net3 PMOS w=4e-6 L=1u
M1 net4 net5 net2 net3 PMOS W=1.44u l=2.4e-7
M3 net0 netl gnd! gnd! NMOS W=3.84u L=180n
M4 net4 netl gnd! gnd! NMOS W=720n L=500n
M5 netl netl gnd! gnd! NMOS W=5.76u L=360n
M7 netl net6 vdd! vdd! PMOS W=360n L=1u
M8 net6 net6 vdd! vdd! PMOS w=0.0000005 L=180n
M10 net8 net9 vdd! vdd! PMOS w=0.000004 L=360n
M11 net8 net8 gnd! gnd! NMOS w=1u L=250n
M12 net9 net8 net10 gnd! NMOS w=0.000004 L=500n
L100 net3 net9 10n
V100 net0 gnd! DC 1.2
.end
