* medium_compound_036
* source_path=corpus/db/medium/925.sp
M102 net21 VB1 VDD VDD NMOS w=0.8u l=0.35u
M1 VOUT2 VB1 VDD VDD PMOS W=960n l=1.8e-7
M0 VOUT1 VB1 VDD VDD PMOS W=2.88u l=2.4e-7
M103 net24 VCM2 VSS VSS NMOS w=4u l=2.4e-7
M104 net24 VCM1 VSS VSS PMOS w=0.5u l=0.35u
M100 net21 net21 net24 VSS NMOS w=0.35u l=0.18u
M7 net14 VOUT2 VSS VSS NMOS w=1u L=250n
M6 net14 VOUT1 VSS ctrl_cf53e5 NMOS W=720n L=500n
M101 net15 net21 net14 VSS PMOS w=2e-6 l=0.24u
I100 VOUT2 ctrl_cf53e5 DC 5e-5
.end
