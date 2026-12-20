* medium_compound_049
* source_path=corpus/db/medium/align_single_ended_telescopic_LG_load_biasp_LV_cr12_1_flat.sp
M100 net0 net1 net2 gnd! NMOS w=4u l=0.35u
M1 net3 net4 net2 gnd! NMOS W=2.88u L=1u
M2 net2 net5 gnd! gnd! NMOS W=1.92u L=180n
M3 net3 net6 net7 vdd! PMOS W=360n L=360n
M102 net7 net3 vdd! vdd! NMOS w=8u l=0.24u
M7 net6 net9 gnd! gnd! NMOS W=960n L=720n
M8 nett net6 vdd! vdd! PMOS W=5.76u L=360n
M9 net6 net6 nett vdd! PMOS W=3.84u L=360n
M11 net11 net9 gnd! gnd! NMOS W=960n L=1u
M12 net9 net11 vdd! vdd! PMOS W=1.92u l=0.35u
I100 net7 vdd! DC 35u
M101 net4 net1 net1 vdd! PMOS w=1u l=0.35u
.end
