* medium_subckt_internal_compound_006
* source_path=corpus/db/medium/align_fully_differential_LG_pmos_l1_cr2_2.sp
.SUBCKT fully_differential Vbiasn Vbiasp Vinn Vinp Voutn Voutp
MM1 Voutn Vbiasp vdd! vdd! PMOS W=1.92u L=720n
MM2 Voutp Vbiasp vdd! vdd! PMOS W=3.84u L=130n
MM4 net14 Vbiasn gnd! gnd! NMOS W=1.44u L=500n
MM3 Voutn Vinp net14 gnd! NMOS W=5.76u L=250n
MM0 Voutp Vinn net14 gnd! NMOS W=7.68u L=720n
.ENDS
.SUBCKT LG_pmos_l1 Biasp Vbiasn Vbiasp
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=1.44u L=500n
M100 Vbiasp Vbiasp vdd! vdd! PMOS w=2e-6 l=2.4e-7
MM10 Vbiasn Biasp vdd! vdd! PMOS W=3.84u L=720n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 220
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=5.76u L=500n
MM0 net12 Vbiasn gnd! gnd! NMOS W=1.44u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=1.44u L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=960n L=720n
M100 Vbiasn Vbiasn Vbiasp vdd! PMOS w=4u l=0.18u
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn Voutp fully_differential
xiLG_pmos_l1 Biasp LG_Vbiasn LG_Vbiasp LG_pmos_l1
xibCR2_2_wilson Biasn Biasp CR2_2_wilson
.end
