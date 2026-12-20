* medium_subckt_internal_compound_064
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_pmos_cr14_2.sp
.SUBCKT fully_differential_pmos Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM7 Voutp Vinn Vbiasp net16 PMOS W=2.88u L=500n
MM6 Voutn Vinp net12 net16 PMOS W=480n L=720n
MM5 net12 Vbiasp vdd! vdd! PMOS W=3.84u l=5e-7
MM9 Voutp Vbiasn vdd! gnd! NMOS W=480n L=1u
MM8 Voutn Vbiasn gnd! gnd! NMOS w=0.000002 L=720n
.ENDS
.SUBCKT LG_pmos Biasn Vbiasp
MM10 Vbiasp Biasn gnd! gnd! NMOS W=5.76u l=5e-7
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=360n L=360n
.ENDS
.SUBCKT CR14_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=1.92u L=250n
MM0 net010 Vbiasn gnd! gnd! NMOS W=960n L=720n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=500n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=480n L=250n
RR0 Vbiasn net010 82k
V100 Vbiasn net010 DC 1.2
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential_pmos
xiLG_pmos Biasn LG_Vbiasp LG_pmos
xibCR14_2 Biasn Vbiasp CR14_2
.end
