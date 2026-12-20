* medium_subckt_inline_expand_103
* source_path=corpus/db/medium/align_fully_differential_miller_compensated_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=480n L=720n
MM10 Vbiasn Biasp vdd! vdd! PMOS W=960n L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=360n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=360n L=180n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=480n L=360n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=7.68u L=180n
.ENDS
MM7_sub1 Voutp net15 vdd! vdd! PMOS W=960n L=360n
MM1_sub1 net22 LG_Vbiasp vdd! vdd! PMOS W=2.88u L=720n
MM2_sub1 net15 LG_Vbiasp vdd! vdd! PMOS W=3.84u L=250n
MM5_sub1 Voutn net22 vdd! vdd! PMOS W=5.76u L=500n
MM8_sub1 Voutp LG_Vbiasn gnd! gnd! NMOS W=720n L=720n
MM3_sub1 net22 Vinp net21 gnd! NMOS W=2.88u L=720n
MM0_sub1 net15 Vinn net21 gnd! NMOS W=7.68u L=360n
MM4_sub1 net21 LG_Vbiasn gnd! gnd! NMOS W=1.92u L=1u
MM6_sub1 Voutn LG_Vbiasn gnd! gnd! NMOS W=480n L=250n
CC1_sub1 Voutp net15 1p
CC0_sub1 Voutn net22 1p
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
