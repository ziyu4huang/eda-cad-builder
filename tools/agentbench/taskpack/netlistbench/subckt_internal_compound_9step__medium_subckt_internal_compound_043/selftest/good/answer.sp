* medium_subckt_internal_compound_043
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr5_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
M100 Voutp Vinn net12 net16 NMOS w=0.5u l=0.35u
MM6 Voutn Vinp net12 net16 PMOS W=480n L=1u
MM5 net12 Vbiasp vdd! vdd! PMOS W=1.92u L=180n
MM9 Voutp Vbiasn gnd! gnd! NMOS W=960n L=720n
MM8 net12 Vbiasn gnd! gnd! NMOS W=360n L=500n
.ENDS
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=5.76u L=360n
MM10 Vbiasn Biasp vdd! vdd! PMOS w=0.000002 L=360n
.ENDS
.SUBCKT CR5_2 Vbiasn Vbiasp
M100 net15 net014 gnd! gnd! PMOS w=4u l=2.4e-7
MM2 Vbiasp Vbiasn net15 gnd! NMOS W=1.44u l=0.18u
MM0 Vbiasn Vbiasn gnd! vdd! NMOS W=1.92u L=360n
MM6 net014 Vbiasp vdd! vdd! PMOS w=2u L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS w=5e-7 L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=1.44u L=360n
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR5_2 Biasn Biasp CR5_2
.end
