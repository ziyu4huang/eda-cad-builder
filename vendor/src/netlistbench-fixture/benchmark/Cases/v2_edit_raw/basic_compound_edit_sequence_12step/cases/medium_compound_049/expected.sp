* medium_compound_049
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr12_1_flat.sp
M100 net0 net1 net2 gnd! PMOS w=4u l=0.18u
M1 net3 net4 net2 gnd! NMOS w=4e-6 L=1u
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=180n
M4 net0 net6 net8 vdd! PMOS W=480n L=500n
M5 net8 net3 vdd! vdd! PMOS W=1.92u L=720n
M6 net7 net3 vdd! vdd! PMOS w=2e-6 L=180n
M7 net6 net9 gnd! net2 NMOS W=960n L=720n
M8 net10 net4 vdd! vdd! PMOS W=5.76u L=360n
M10 net9 net9 gnd! gnd! NMOS W=720n L=1u
M11 net11 net9 gnd! gnd! NMOS W=960n L=1u
M12 net9 net11 vdd! vdd! PMOS W=1.92u L=360n
C100 net7 gnd! 2e-12
L100 net2 net11 10n
R100 net3 net2 17
I100 vdd! net6 DC 5e-5
I101 net0 net4 DC 35u
.end
