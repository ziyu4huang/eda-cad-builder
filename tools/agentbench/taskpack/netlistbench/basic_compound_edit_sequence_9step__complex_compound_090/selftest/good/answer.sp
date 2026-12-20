* complex_compound_090
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_pmos_l1_cr2_2_flat.sp
M0 net0 net1 vdd! vdd! PMOS W=960n L=1u
M1 neta net3 vdd! vdd! PMOS W=480n L=720n
M2 net1 net3 vdd! vdd! PMOS w=0.000004 L=180n
M3 net4 neta vdd! vdd! PMOS W=480n L=130n
M4 net0 net5 gnd! gnd! NMOS W=720n L=720n
M5 neta net6 net7 gnd! NMOS W=1.44u L=250n
M6 net1 net8 net7 gnd! NMOS W=3.84u L=180n
M100 net7 net5 gnd! gnd! NMOS w=1u l=0.35u
M103 net4 net5 gnd! gnd! NMOS w=2e-6 l=2.4e-7
M9 net3 net5 gnd! gnd! NMOS W=5.76u L=360n
M10 net5 net5 gnd! gnd! NMOS W=720n L=500n
M11 net3 net3 vdd! vdd! PMOS W=720n L=250n
M12 net5 net9 vdd! vdd! PMOS W=7.68u L=1u
M101 net9 net10 net11 gnd! NMOS w=4u l=0.35u
M14 net10 ctrl_dc56ec gnd! gnd! NMOS W=480n L=720n
M15 net9 net9 vdd! vdd! PMOS W=720n L=1u
M16 net10 net9 vdd! vdd! PMOS w=0.000001 L=500n
C100 net6 vdd! 3p
M102 net9 net10 net9 vdd! PMOS w=4u l=0.18u
.end
