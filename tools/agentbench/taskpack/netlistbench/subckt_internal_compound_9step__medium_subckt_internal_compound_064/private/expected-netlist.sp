* medium_subckt_internal_compound_064
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn net12 ctrl_c0f187 PMOS W=2.88u L=500n
MM6 Voutn Vinp net12 net16 PMOS W=480n L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=3.84u l=0.18u
MM9 Voutp Vbiasn net16 gnd! NMOS W=480n L=1u
MM8 Voutn Vbiasn gnd! ctrl_c0f187 NMOS W=1.44u L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
M102 Vbiasp Vbiasn gnd! gnd! PMOS w=0.35u l=0.35u
M101 net010 Vbiasn gnd! gnd! NMOS w=2e-6 l=0.35u
MM3 Vbiasp ctrl_0f27f6 vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=250n
RR0 Vbiasn net010 82k
M100 Vbiasp net010 Vbiasp gnd! NMOS w=4u l=0.18u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
