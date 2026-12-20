* medium_subckt_inline_expand_127
* source_path=corpus/db/medium/align_fully_differential_pmos_LG_nmos_cr13_1.sp
.SUBCKT LG_nmos Biasp Vbiasn
MM8 Vbiasn Vbiasn gnd! gnd! NMOS W=7.68u L=1u
MM10 Vbiasn Biasp vdd! vdd! PMOS W=7.68u L=250n
.ENDS
.SUBCKT CR13_2 Vbiasn Vbiasp
MM2 Vbiasp Vbiasn gnd! gnd! NMOS W=7.68u L=500n
MM0 Vbiasn Vbiasn gnd! gnd! NMOS W=720n L=250n
MM3 Vbiasp Vbiasp vdd! vdd! PMOS W=5.76u L=180n
MM1 Vbiasn Vbiasp vdd! vdd! PMOS W=720n L=360n
.ENDS
MM7_sub1 Voutp Vinn net12 net16 PMOS W=960n L=360n
MM6_sub1 Voutn Vinp net12 net16 PMOS W=3.84u L=180n
MM5_sub1 net12 LG_Vbiasp vdd! vdd! PMOS W=7.68u L=130n
MM9_sub1 Voutp LG_Vbiasn gnd! gnd! NMOS W=960n L=1u
MM8_sub1 Voutn LG_Vbiasn gnd! gnd! NMOS W=5.76u L=250n
xiLG_nmos Biasp LG_Vbiasn LG_nmos
xibCR13_2 Biasn Biasp CR13_2
.end
