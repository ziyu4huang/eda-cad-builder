* medium_compound_055
* source_path=corpus/db/medium/align_single_ended_pmos_LG_npmos_cr2_2_flat.sp
M0 net0 net1 gnd! gnd! NMOS w=5e-7 L=1u
M1 net1 net1 gnd! gnd! NMOS W=3.84u L=250n
M2 net0 ctrl_5431c8 net3 net4 PMOS W=3.84u L=180n
M100 net1 net5 net3 net4 NMOS w=0.8u l=0.35u
M4 net3 net6 vdd! vdd! PMOS W=7.68u L=500n
M6 net7 net7 gnd! gnd! NMOS w=2u L=180n
M7 net8 net9 gnd! gnd! NMOS W=7.68u l=0.35u
M8 net6 ctrl_ef176d vdd! vdd! PMOS W=360n L=130n
M101 net8 net8 vdd! vdd! NMOS w=0.35u l=2.4e-7
M12 net11 net9 gnd! gnd! NMOS W=1.92u l=0.00000018
M14 net11 net7 vdd! vdd! PMOS W=960n L=720n
I100 net11 gnd! DC 20u
L100 net6 net11 47n
.end
