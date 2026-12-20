* complex_subckt_internal_compound_083
* source_path=corpus/db/complex/align_fully_differential_miller_compensated_LG_nmos_l1_cr2_2.sp
.SUBCKT fully_differential_miller_compensated Vbiasn Vbiasp Vinn Vinp Voutn
MM7 Voutp net15 vdd! vdd! PMOS W=1.44u L=130n
MM1 net22 Vbiasp vdd! vdd! PMOS W=7.68u L=360n
MM2 net15 Vbiasp vdd! vdd! PMOS W=960n L=180n
MM5 Voutn net22 vdd! vdd! PMOS W=7.68u L=500n
MM8 Voutp Vbiasn gnd! gnd! NMOS W=960n L=360n
MM3 net22 Vinp net21 net22 NMOS W=1.44u L=500n
MM0 net15 Vinn net21 gnd! NMOS W=360n L=180n
MM4 net21 Vbiasn gnd! gnd! NMOS W=5.76u L=500n
MM6 Voutn Vbiasn gnd! gnd! NMOS W=1.92u L=130n
CC1 Voutp net15 1p
CC0 Voutn net22 1p
L100 Vbiasp gnd! 100n
.ENDS
.SUBCKT LG_nmos_l1 Biasn Vbiasn Vbiasp
MM2 Vbiasn gnd! gnd! gnd! NMOS W=2.88u L=130n
MM10 Vbiasp Biasn gnd! gnd! NMOS W=1.44u L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS w=4e-6 L=360n
MM0 Vbiasp Vbiasp ctrl_92ce58 vdd! PMOS W=360n L=720n
.ENDS
.SUBCKT CR2_2_wilson Vbiasn Vbiasp
RR0 Vbiasn gnd! 680
MM2 Vbiasp net12 Vbiasn gnd! NMOS W=3.84u L=250n
MM0 net12 Vbiasn gnd! gnd! NMOS W=3.84u L=130n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=1u
MM1 net12 Vbiasp vdd! vdd! PMOS W=480n L=180n
V100 Vbiasp 0 DC 0.9
.ENDS
xiota LG_Vbiasn LG_Vbiasp Vinn Vinp Voutn fully_differential_miller_compensated
xiLG_nmos_l1 Biasn LG_Vbiasn LG_Vbiasp LG_nmos_l1
xibCR2_2_wilson Biasn Vbiasp CR2_2_wilson
.end
